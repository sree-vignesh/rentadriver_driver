import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentadriver_companion/core/api/api_client.dart';
import 'package:rentadriver_companion/core/auth/auth_provider.dart';
import 'package:rentadriver_companion/core/storage/secure_storage.dart';
import 'package:rentadriver_companion/features/home/driver_status_service.dart';
import 'package:rentadriver_companion/models/driver_status.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  DriverStatus? _driverStatus;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDriverStatus();
  }

  Future<void> _loadDriverStatus() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final statusService = DriverStatusService(
        apiClient: ApiClient(secureStorage: SecureStorage()),
      );

      final status = await statusService.getStatus();

      setState(() {
        _driverStatus = status;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    await ref.read(authProvider.notifier).logout();
    if (mounted) {
      context.go('/phone');
    }
  }

  Color _getStatusColor() {
    if (_driverStatus == null) return Colors.grey;
    if (_driverStatus!.isVerified) return Colors.green;
    if (_driverStatus!.isDLSubmitted) return Colors.orange;
    if (_driverStatus!.isRejected) return Colors.red;
    return Colors.red;
  }

  IconData _getStatusIcon() {
    if (_driverStatus == null) return Icons.help_outline;
    if (_driverStatus!.isVerified) return Icons.verified;
    if (_driverStatus!.isDLSubmitted) return Icons.pending;
    return Icons.cancel_outlined;
  }

  String _getStatusText() {
    if (_driverStatus == null) return 'Unknown';
    return _driverStatus!.verificationStatus;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Dashboard'),
        actions: _buildAppBarActions(),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? _buildErrorView()
                : _buildContent(),
      ),
    );
  }

  List<Widget> _buildAppBarActions() {
    if (_isLoading || _driverStatus == null) {
      return [
        IconButton(
          icon: const Icon(Icons.logout),
          onPressed: _logout,
          tooltip: 'Logout',
        ),
      ];
    }

    return [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: InkWell(
          onTap: _showVerificationDetails,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _getStatusColor().withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _getStatusColor(), width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_getStatusIcon(), size: 16, color: _getStatusColor()),
                const SizedBox(width: 6),
                Text(
                  _getStatusText().toUpperCase(),
                  style: TextStyle(
                    color: _getStatusColor(),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(width: 8),
      GestureDetector(
        onTap: _showVerificationDetails,
        child: const CircleAvatar(
          radius: 16,
          backgroundColor: Colors.blueAccent,
          child: Icon(Icons.person, size: 20, color: Colors.white),
        ),
      ),
      const SizedBox(width: 8),
      IconButton(
        icon: const Icon(Icons.logout, size: 20),
        onPressed: _logout,
        tooltip: 'Logout',
      ),
      const SizedBox(width: 4),
    ];
  }

  void _showVerificationDetails() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Icon(
                _getStatusIcon(),
                size: 64,
                color: _getStatusColor(),
              ),
              const SizedBox(height: 16),
              Text(
                'Verification Status',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                _getStatusText().toUpperCase(),
                style: TextStyle(
                  color: _getStatusColor(),
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _getStatusDescription(),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              if (_driverStatus?.isNotVerified ?? false || (_driverStatus?.isRejected ?? false))
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      context.push('/dl-verification');
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Complete Verification'),
                  ),
                ),
              if (_driverStatus?.isVerified ?? false)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Close'),
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  String _getStatusDescription() {
    if (_driverStatus == null) return 'No status information available.';
    if (_driverStatus!.isVerified) {
      return 'You are verified! You can now accept ride requests and start earning.';
    }
    if (_driverStatus!.isDLSubmitted) {
      return 'Your driving license has been submitted and is currently under review. We will notify you once it is approved.';
    }
    if (_driverStatus!.isRejected) {
      return 'Your verification was rejected. Please review your details and re-submit for verification.';
    }
    return 'Please complete your driver license verification to start participating in the platform.';
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[300],
            ),
            const SizedBox(height: 16),
            Text(
              'Error Loading Status',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadDriverStatus,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return RefreshIndicator(
      onRefresh: _loadDriverStatus,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Welcome Message
            Text(
              'Welcome Back!',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 24),

            // Due Amount Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const Icon(
                      Icons.account_balance_wallet,
                      size: 48,
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Due Amount',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '₹${_driverStatus?.dueAmount.toStringAsFixed(2) ?? '0.00'}',
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: _driverStatus != null && _driverStatus!.dueAmount > 0
                                ? Colors.red
                                : Colors.green,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
