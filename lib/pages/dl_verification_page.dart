import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rentadriver_companion/core/api/api_client.dart';
import 'package:rentadriver_companion/core/storage/secure_storage.dart';
import 'package:rentadriver_companion/features/dl_verification/dl_verification_service.dart';

class DlVerificationPage extends StatefulWidget {
  const DlVerificationPage({super.key});

  @override
  State<DlVerificationPage> createState() => _DlVerificationPageState();
}

class _DlVerificationPageState extends State<DlVerificationPage> {
  late final DlVerificationService _verificationService;
  final _formKey = GlobalKey<FormState>();
  
  final _dlController = TextEditingController();
  final _dobController = TextEditingController();
  final _captchaController = TextEditingController();
  
  String? _sessionId;
  String? _captchaBase64;
  String? _verificationStatus;
  bool _isLoading = false;
  bool _isInitializing = true;
  String? _errorMessage;
  Timer? _statusTimer;

  @override
  void initState() {
    super.initState();
    _verificationService = DlVerificationService(
      apiClient: ApiClient(secureStorage: SecureStorage()),
    );
    _initializeData();
  }

  @override
  void dispose() {
    _dlController.dispose();
    _dobController.dispose();
    _captchaController.dispose();
    _statusTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeData() async {
    setState(() => _isInitializing = true);
    await Future.wait([
      _startSession(),
      _fetchStatus(),
    ]);
    _startStatusPolling();
    setState(() => _isInitializing = false);
  }

  Future<void> _startSession() async {
    try {
      final data = await _verificationService.startVerification();
      setState(() {
        _sessionId = data['sessionId'];
        // Handle both possible keys from backend
        String? rawCaptcha = data['captchaBase64'] ?? data['captchaImage'];
        if (rawCaptcha != null) {
          // Remove prefix if exists (data:image/png;base64,)
          _captchaBase64 = rawCaptcha.contains(',') 
              ? rawCaptcha.split(',').last 
              : rawCaptcha;
        }
        _errorMessage = null;
      });
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    }
  }

  Future<void> _fetchStatus() async {
    try {
      final data = await _verificationService.getVerificationStatus();
      setState(() {
        _verificationStatus = data['verificationStatus'];
      });
    } catch (e) {
      // Fail silently for background status check
    }
  }

  void _startStatusPolling() {
    _statusTimer?.cancel();
    _statusTimer = Timer.periodic(const Duration(seconds: 30), (_) => _fetchStatus());
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_sessionId == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _verificationService.submitVerification(
        sessionId: _sessionId!,
        dlNumber: _dlController.text,
        dob: _dobController.text,
        captcha: _captchaController.text,
      );
      
      await _fetchStatus();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('DL submitted successfully. Waiting for approval.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString());
      _startSession(); // Reload CAPTCHA on error
      _captchaController.clear();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getStatusDisplay() {
    switch (_verificationStatus) {
      case 'DL_SUBMITTED':
        return '⏳ Under Review';
      case 'VERIFIED':
        return '✅ Verified';
      case 'REJECTED':
        return '❌ Rejected (Reapply)';
      default:
        return 'Not Verified';
    }
  }

  bool _isFormLocked() {
    return _verificationStatus == 'DL_SUBMITTED' || _verificationStatus == 'VERIFIED';
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final isLocked = _isFormLocked();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Driving License Verification'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Status area
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Verification Status',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _getStatusDisplay(),
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.blue.shade900,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              if (!isLocked) ...[
                // CAPTCHA area
                if (_captchaBase64 != null)
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Image.memory(
                          base64Decode(_captchaBase64!),
                          height: 60,
                          fit: BoxFit.contain,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _isLoading ? null : _startSession,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Refresh CAPTCHA'),
                      ),
                    ],
                  )
                else
                  const Center(child: Text('Failed to load CAPTCHA')),
                
                const SizedBox(height: 16),

                TextFormField(
                  controller: _dlController,
                  enabled: !_isLoading,
                  decoration: const InputDecoration(
                    labelText: 'DL Number',
                    hintText: 'e.g., MH1220101234567',
                    prefixIcon: Icon(Icons.badge),
                  ),
                  validator: (v) => v!.isEmpty ? 'Enter DL number' : null,
                  textCapitalization: TextCapitalization.characters,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _dobController,
                  enabled: !_isLoading,
                  readOnly: true,
                  onTap: _selectDate,
                  decoration: const InputDecoration(
                    labelText: 'Date of Birth',
                    hintText: 'DD-MM-YYYY',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  validator: (v) => v!.isEmpty ? 'Select Date of Birth' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _captchaController,
                  enabled: !_isLoading,
                  decoration: const InputDecoration(
                    labelText: 'CAPTCHA',
                    hintText: 'Enter characters shown above',
                    prefixIcon: Icon(Icons.security),
                  ),
                  validator: (v) => v!.isEmpty ? 'Enter CAPTCHA' : null,
                ),
                const SizedBox(height: 24),

                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),

                ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Submit'),
                ),
              ] else if (_verificationStatus == 'DL_SUBMITTED')
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      Icon(Icons.hourglass_empty, size: 64, color: Colors.blue),
                      SizedBox(height: 16),
                      Text(
                        'Your DL has been submitted and is under review.\nPlease check back later.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                )
              else if (_verificationStatus == 'VERIFIED')
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      Icon(Icons.check_circle, size: 64, color: Colors.green),
                      SizedBox(height: 16),
                      Text(
                        'Your Driving License is verified!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
