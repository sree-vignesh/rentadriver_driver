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
          SnackBar(
            content: const Text('DL submitted successfully. Waiting for approval.'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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

  Color _getStatusColor() {
    switch (_verificationStatus) {
      case 'DL_SUBMITTED': return const Color(0xFFFBBC05);
      case 'VERIFIED': return const Color(0xFF34A853);
      case 'REJECTED': return const Color(0xFFEA4335);
      default: return Colors.grey;
    }
  }

  String _getStatusDisplay() {
    switch (_verificationStatus) {
      case 'DL_SUBMITTED': return 'In Review';
      case 'VERIFIED': return 'Verified';
      case 'REJECTED': return 'Rejected';
      default: return 'Not Started';
    }
  }

  bool _isFormLocked() {
    return _verificationStatus == 'DL_SUBMITTED' || _verificationStatus == 'VERIFIED';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    if (_isInitializing) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      );
    }

    final isLocked = _isFormLocked();
    final statusColor = _getStatusColor();

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('DL Verification'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Status Card
              Card(
                color: statusColor.withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: statusColor.withValues(alpha: 0.2), width: 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _getStatusIcon(),
                          color: statusColor,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Verification Status',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              _getStatusDisplay(),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              if (!isLocked) ...[
                // Instruction Text
                Text(
                  'Enter License Details',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Please provide your details exactly as shown on your Driving License.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        // CAPTCHA area
                        if (_captchaBase64 != null)
                          Container(
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.only(bottom: 24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.grey[100]!),
                            ),
                            child: Column(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.memory(
                                    base64Decode(_captchaBase64!),
                                    height: 50,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                InkWell(
                                  onTap: _isLoading ? null : _startSession,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.refresh_rounded, size: 16, color: theme.colorScheme.primary),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Refresh CAPTCHA',
                                        style: TextStyle(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        
                        TextFormField(
                          controller: _dlController,
                          enabled: !_isLoading,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                          decoration: const InputDecoration(
                            labelText: 'DL Number',
                            hintText: 'e.g., MH1220101234567',
                            prefixIcon: Icon(Icons.badge_rounded),
                          ),
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                          textCapitalization: TextCapitalization.characters,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _dobController,
                          enabled: !_isLoading,
                          readOnly: true,
                          onTap: _selectDate,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                          decoration: const InputDecoration(
                            labelText: 'Date of Birth',
                            hintText: 'DD-MM-YYYY',
                            prefixIcon: Icon(Icons.calendar_month_rounded),
                          ),
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _captchaController,
                          enabled: !_isLoading,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                          decoration: const InputDecoration(
                            labelText: 'CAPTCHA',
                            hintText: 'Enter code shown above',
                            prefixIcon: Icon(Icons.security_rounded),
                          ),
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),

                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red[100]!),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red[900], fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),

                ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('Verify & Submit'),
                ),
              ] else ...[
                // Locked States
                _buildLockedState(theme),
              ],
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLockedState(ThemeData theme) {
    final statusColor = _getStatusColor();
    final isVerified = _verificationStatus == 'VERIFIED';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isVerified ? Icons.check_circle_rounded : Icons.hourglass_top_rounded,
              size: 64,
              color: statusColor,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            isVerified ? 'Verification Complete!' : 'Submission Received',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            isVerified 
              ? 'Your driving license has been successfully verified. You are now authorized to accept rides.' 
              : 'Your application is being processed by our team. You will be notified once the review is complete.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: Colors.grey[600],
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
          if (isVerified) ...[
            const SizedBox(height: 48),
             ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Return to Home'),
              ),
          ],
        ],
      ),
    );
  }

  IconData _getStatusIcon() {
    switch (_verificationStatus) {
      case 'DL_SUBMITTED': return Icons.hourglass_empty_rounded;
      case 'VERIFIED': return Icons.check_circle_rounded;
      case 'REJECTED': return Icons.cancel_rounded;
      default: return Icons.info_outline_rounded;
    }
  }
}
