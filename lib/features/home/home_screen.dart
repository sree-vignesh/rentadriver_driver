import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentadriver_companion/core/api/api_client.dart';
import 'package:rentadriver_companion/core/auth/auth_provider.dart';
import 'package:rentadriver_companion/core/storage/secure_storage.dart';
import 'package:rentadriver_companion/features/home/driver_status_service.dart';
import 'package:rentadriver_companion/models/driver_status.dart';

import 'package:shimmer/shimmer.dart';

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
    if (_driverStatus!.isVerified) return const Color(0xFF34A853);
    if (_driverStatus!.isDLSubmitted) return const Color(0xFFFBBC05);
    if (_driverStatus!.isRejected) return const Color(0xFFEA4335);
    return const Color(0xFFEA4335);
  }

  IconData _getStatusIcon() {
    if (_driverStatus == null) return Icons.help_outline_rounded;
    if (_driverStatus!.isVerified) return Icons.verified_rounded;
    if (_driverStatus!.isDLSubmitted) return Icons.pending_actions_rounded;
    return Icons.error_outline_rounded;
  }

  String _getStatusText() {
    if (_driverStatus == null) return 'Unknown';
    switch (_driverStatus!.verificationStatus) {
      case 'DL_SUBMITTED': return 'In Review';
      case 'VERIFIED': return 'Verified';
      case 'REJECTED': return 'Rejected';
      default: return 'Not Verified';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'RentADriver',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
            color: theme.colorScheme.primary,
            letterSpacing: -1,
          ),
        ),
        actions: _buildAppBarActions(theme),
      ),
      body: SafeArea(
        child: _isLoading
            ? _buildShimmerLoading(theme)
            : RefreshIndicator(
                onRefresh: _loadDriverStatus,
                child: _errorMessage != null
                    ? _buildErrorView(theme)
                    : _buildContent(theme),
              ),
      ),
    );
  }

  List<Widget> _buildAppBarActions(ThemeData theme) {
    if (_isLoading || _driverStatus == null) {
      return [
        IconButton(
          icon: const Icon(Icons.logout_rounded),
          onPressed: _logout,
          tooltip: 'Logout',
        ),
        const SizedBox(width: 8),
      ];
    }

    final statusColor = _getStatusColor();

    return [
      Center(
        child: InkWell(
          onTap: _showVerificationDetails,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: statusColor.withValues(alpha: 0.2), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_getStatusIcon(), size: 14, color: statusColor),
                const SizedBox(width: 6),
                Text(
                  _getStatusText(),
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(width: 12),
      GestureDetector(
        onTap: _showVerificationDetails,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.1), width: 2),
          ),
          child: const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFFF1F4F9),
            child: Icon(Icons.person_rounded, size: 22, color: Color(0xFF1A73E8)),
          ),
        ),
      ),
      const SizedBox(width: 4),
      IconButton(
        icon: const Icon(Icons.logout_rounded, size: 22),
        onPressed: _logout,
        tooltip: 'Logout',
      ),
      const SizedBox(width: 8),
    ];
  }

  void _showVerificationDetails() {
    final theme = Theme.of(context);
    final statusColor = _getStatusColor();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: const EdgeInsets.fromLTRB(32, 12, 32, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getStatusIcon(),
                  size: 56,
                  color: statusColor,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Verification Status',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _getStatusText(),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getStatusDescription(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.black87,
                    height: 1.6,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              if ((_driverStatus?.isNotVerified ?? false) || (_driverStatus?.isRejected ?? false))
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    context.push('/dl-verification');
                  },
                  child: const Text('Complete Verification'),
                ),
              if ((_driverStatus?.isVerified ?? false) || (_driverStatus?.isDLSubmitted ?? false))
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Got it'),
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
      return 'Congratulations! You are now a verified partner. You can start accepting ride requests and grow your earnings.';
    }
    if (_driverStatus!.isDLSubmitted) {
      return 'We have received your documents. Our team is currently reviewing them. Usually, this takes 24-48 hours.';
    }
    if (_driverStatus!.isRejected) {
      return 'Unfortunately, your verification was not successful. This could be due to unclear document photos. Please try again.';
    }
    return 'To start driving and earning with us, we need to verify your driving license. It only takes a few minutes!';
  }

  Widget _buildShimmerLoading(ThemeData theme) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[100]!,
      highlightColor: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 200, height: 32, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
            const SizedBox(height: 32),
            Container(width: double.infinity, height: 180, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24))),
            const SizedBox(height: 24),
            Container(width: 150, height: 24, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
            const SizedBox(height: 16),
            Row(
              children: List.generate(3, (index) => Expanded(
                child: Container(
                  height: 100,
                  margin: EdgeInsets.only(right: index == 2 ? 0 : 12),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                ),
              )),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.red[50], shape: BoxShape.circle),
              child: const Icon(Icons.wifi_off_rounded, size: 64, color: Colors.redAccent),
            ),
            const SizedBox(height: 32),
            Text(
              'Oops! Something went wrong',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], height: 1.5),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 200,
              child: ElevatedButton.icon(
                onPressed: _loadDriverStatus,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: const Text('Retry'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(ThemeData theme) {
    final isDue = _driverStatus != null && _driverStatus!.dueAmount > 0;
    
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Welcome Message
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome Back!',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Ready to Drive?',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (_driverStatus?.isVerified ?? false)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.notifications_active_rounded, color: theme.colorScheme.primary),
                ),
            ],
          ),
          const SizedBox(height: 32),

          // Due Amount Card (Premium)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDue 
                  ? [const Color(0xFFFEF2F2), const Color(0xFFFEE2E2)]
                  : [const Color(0xFF1A73E8), const Color(0xFF1557B0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: (isDue ? Colors.red : theme.colorScheme.primary).withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Stack(
                children: [
                  Positioned(
                    right: -20,
                    top: -20,
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.account_balance_wallet_rounded,
                                color: isDue ? Colors.redAccent : Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              'Wallet Balance',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: isDue ? Colors.red[800] : Colors.white.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          '₹${_driverStatus?.dueAmount.toStringAsFixed(2) ?? '0.00'}',
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: isDue ? Colors.red[900] : Colors.white,
                            letterSpacing: -1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isDue ? 'Outstanding due amount' : 'No outstanding dues',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isDue ? Colors.red[700] : Colors.white70,
                            fontWeight: FontWeight.w500,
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
          
          // Quick Actions Section
          Text(
            'Quick Actions',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 16),
          _buildQuickActionGrid(theme),
          
          const SizedBox(height: 32),
          
          // Insight / Info Card
          if (_driverStatus?.isNotVerified ?? false)
            _buildActionRequiredCard(theme),
        ],
      ),
    );
  }

  Widget _buildQuickActionGrid(ThemeData theme) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 0.9,
      children: [
        _buildActionItem(theme, Icons.history_rounded, 'History', Colors.orange),
        _buildActionItem(theme, Icons.settings_rounded, 'Settings', Colors.blueGrey),
        _buildActionItem(theme, Icons.help_center_rounded, 'Support', Colors.teal),
      ],
    );
  }

  Widget _buildActionItem(ThemeData theme, IconData icon, String label, Color color) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey[100]!),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionRequiredCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9DB),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFF2B2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Finish account setup',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF664D03),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Upload your DL to start working.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF664D03),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: () => context.push('/dl-verification'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(80, 40),
              backgroundColor: const Color(0xFFF08C00),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Start', style: TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }
}
