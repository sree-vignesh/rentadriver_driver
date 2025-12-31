import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:rentadriver_companion/core/auth/auth_provider.dart';
import 'package:rentadriver_companion/features/home/home_service.dart';
import 'package:rentadriver_companion/models/driver.dart';
import 'package:rentadriver_companion/models/driver_status.dart';
import 'package:rentadriver_companion/models/ride.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;
  DriverStatus? _status;
  Driver? _driver;
  List<Ride> _rides = [];
  Ride? _activeRide;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final service = ref.read(homeServiceProvider);
      
      // Fetch status, driver info, and rides feed in parallel
      final results = await Future.wait([
        service.getStatus(),
        service.getDriverInfo(),
        service.getRidesFeed(),
      ]);

      if (mounted) {
        setState(() {
          _status = results[0] as DriverStatus;
          _driver = results[1] as Driver;
          _rides = results[2] as List<Ride>;
          _activeRide = _driver?.activeRide;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    await ref.read(authProvider.notifier).logout();
    if (mounted) {
      context.go('/phone');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(theme),
      body: SafeArea(
        child: _isLoading
            ? _buildShimmerLoading(theme)
            : _errorMessage != null
                ? _buildErrorView(theme)
                : IndexedStack(
                    index: _currentIndex,
                    children: [
                      _buildMarketplaceView(theme),
                      _buildDashboardView(theme),
                      _buildAccountView(theme),
                    ],
                  ),
      ),
      bottomNavigationBar: _buildBottomNav(theme),
    );
  }

  PreferredSizeWidget _buildAppBar(ThemeData theme) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _currentIndex == 0 
                ? 'Ride Marketplace' 
                : _currentIndex == 1 
                    ? 'My Dashboard' 
                    : 'Account Settings',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
              color: const Color(0xFF0F172A),
              letterSpacing: -0.5,
            ),
          ),
          if (_currentIndex == 0)
            Text(
              'Available rides near you',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey[500],
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
      actions: [
        if (!_isLoading && _status != null)
          _buildVerificationPill(theme),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildVerificationPill(ThemeData theme) {
    final statusColor = _getStatusColor();
    return Center(
      child: InkWell(
        onTap: _showVerificationDetails,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          margin: const EdgeInsets.only(right: 16),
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
    );
  }

  Widget _buildBottomNav(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        backgroundColor: Colors.white,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: theme.colorScheme.primary,
        unselectedItemColor: Colors.grey[400],
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_rounded),
            activeIcon: Icon(Icons.explore_rounded),
            label: 'Marketplace',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_rounded),
            activeIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  // --- Marketplace View ---
  Widget _buildMarketplaceView(ThemeData theme) {
    if (_rides.isEmpty && _activeRide == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.directions_car_rounded, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No rides available right now',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'We\'ll notify you when new rides appear.',
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500]),
            ),
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: _loadAllData,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Refresh Feed'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_activeRide != null) ...[
            Text(
              'Active Ride',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            _buildActiveRideCard(theme, _activeRide!),
            const SizedBox(height: 32),
            if (_rides.isNotEmpty) ...[
              Text(
                'Available Marketplace',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
            ],
          ],
          ..._rides.map((ride) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildRideCard(theme, ride),
          )),
        ],
      ),
    );
  }

  Widget _buildActiveRideCard(ThemeData theme, Ride ride) {
    final isStarted = ride.isStarted;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isStarted ? 'IN PROGRESS' : 'ACCEPTED',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '₹${ride.fare.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildLocationRow(Icons.radio_button_checked_rounded, Colors.blueAccent, ride.start, textColor: Colors.white),
          const SizedBox(height: 12),
          _buildLocationRow(Icons.location_on_rounded, Colors.redAccent, ride.end, textColor: Colors.white),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
                    ),
                    Text(
                      ride.customerName,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                  ],
                ),
              ),
              if (!isStarted)
                ElevatedButton(
                  onPressed: () => _startRide(ride),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF0F172A),
                    minimumSize: const Size(100, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Start Ride', style: TextStyle(fontWeight: FontWeight.w900)),
                )
              else
                ElevatedButton(
                  onPressed: () => _showCompletionDialog(ride),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent,
                    foregroundColor: const Color(0xFF0F172A),
                    minimumSize: const Size(100, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Complete', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _startRide(Ride ride) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await ref.read(homeServiceProvider).startRide(ride.id);
      
      if (mounted) {
        Navigator.pop(context);
        _loadAllData();
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showCompletionDialog(Ride ride) {
    final controller = TextEditingController(text: ride.fare.toStringAsFixed(0));
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Complete Ride', style: TextStyle(fontWeight: FontWeight.w900)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enter actual amount collected from user:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                prefixText: '₹ ',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(controller.text) ?? ride.fare;
              Navigator.pop(context);
              _completeRide(ride, amount);
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Future<void> _completeRide(Ride ride, double amount) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await ref.read(homeServiceProvider).completeRide(ride.id, amount);
      
      if (mounted) {
        Navigator.pop(context);
        _loadAllData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ride completed successfully!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildRideCard(ThemeData theme, Ride ride) {
    final isBlocked = _status?.accountStatus == 'PAYMENT_BLOCKED';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '₹${ride.fare.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${DateFormat.yMMMd().format(ride.date)} • ${ride.distance} km',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildLocationRow(Icons.radio_button_checked_rounded, const Color(0xFF1A73E8), ride.start),
          Padding(
            padding: const EdgeInsets.only(left: 11),
            child: Container(
              height: 16,
              width: 2,
              color: Colors.grey[100],
            ),
          ),
          _buildLocationRow(Icons.location_on_rounded, const Color(0xFFEA4335), ride.end),
          const SizedBox(height: 20),
          Divider(color: Colors.grey[50]),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer',
                      style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[500]),
                    ),
                    Text(
                      ride.customerName,
                      style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              if (_activeRide == null)
                ElevatedButton(
                  onPressed: isBlocked ? null : () => _acceptRide(ride),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isBlocked ? Colors.grey[200] : theme.colorScheme.primary,
                    minimumSize: const Size(120, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    isBlocked ? 'Blocked' : 'Accept Ride',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationRow(IconData icon, Color color, String address, {Color textColor = const Color(0xFF334155)}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            address,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: textColor,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _acceptRide(Ride ride) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await ref.read(homeServiceProvider).acceptRide(ride.id);
      
      if (mounted) {
        Navigator.pop(context); // Pop loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully accepted ride to ${ride.end}'),
            backgroundColor: Colors.green,
          ),
        );
        _loadAllData();
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  // --- Dashboard View ---
  Widget _buildDashboardView(ThemeData theme) {
    final isDue = (_status?.dueAmount ?? 0) > 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Premium Wallet Card
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDue 
                    ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                    : [const Color(0xFF2563EB), const Color(0xFF1D4ED8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: (isDue ? const Color(0xFF1E293B) : const Color(0xFF2563EB)).withValues(alpha: 0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -40,
                  top: -40,
                  child: CircleAvatar(
                    radius: 100,
                    backgroundColor: Colors.white.withValues(alpha: 0.03),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Outstanding',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.7),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '₹${_status?.dueAmount.toStringAsFixed(2) ?? '0.00'}',
                                style: theme.textTheme.displaySmall?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: -1,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 28),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          _buildStatItem('Rides', _driver?.rides?.length.toString() ?? '0'),
                          const SizedBox(width: 32),
                          // _buildStatItem('Rating', '4.8'),
                          const SizedBox(width: 32),
                          _buildStatItem('Status', isDue ? 'Blocked' : 'Active'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 40),
          Text(
            'Service Breakdown',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildInfoSquare(
                  theme: theme,
                  icon: Icons.history_rounded,
                  title: 'Ride History',
                  subtitle: 'See past activity',
                  onTap: () => context.push('/ride-history'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildInfoSquare(
                  theme: theme,
                  icon: Icons.payments_rounded,
                  title: 'Payments',
                  subtitle: 'See your earnings',
                  onTap: () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildQuickActionTile(theme, Icons.support_agent_rounded, 'Help & Support', 'Get help with your account'),
          const SizedBox(height: 8),
          _buildQuickActionTile(theme, Icons.info_outline_rounded, 'Terms & Conditions', 'View our policies'),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12, fontWeight: FontWeight.w600),
        ),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }

  Widget _buildInfoSquare({
    required ThemeData theme,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 24),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            Text(subtitle, style: TextStyle(color: Colors.grey[500], fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionTile(ThemeData theme, IconData icon, String title, String subtitle) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
        child: Icon(icon, color: Colors.grey[700], size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
      onTap: () {},
    );
  }

  // --- Account View ---
  Widget _buildAccountView(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.1), width: 4),
            ),
            child: const CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFFF1F5F9),
              child: Icon(Icons.person_rounded, size: 50, color: Color(0xFF475569)),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _driver?.name ?? 'Complete your profile',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          Text(
            _driver?.phone ?? '',
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[500], fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 40),
          _buildAccountItem(theme, Icons.email_rounded, 'Email', _driver?.email ?? 'Not set'),
          _buildAccountItem(theme, Icons.location_city_rounded, 'City', _driver?.city ?? 'Not set'),
          _buildAccountItem(theme, Icons.language_rounded, 'Language', _driver?.language ?? 'English'),
          const SizedBox(height: 24),
          Divider(color: Colors.grey[100]),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            label: const Text('Logout Session', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountItem(ThemeData theme, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 20, color: Colors.grey[600]),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.w600)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ],
          ),
        ],
      ),
    );
  }

  // --- Helpers ---
  Color _getStatusColor() {
    if (_status == null) return Colors.grey;
    final vs = _status!.verificationStatus.toUpperCase();
    if (vs == 'VERIFIED') return const Color(0xFF10B981);
    if (vs == 'DL_SUBMITTED') return const Color(0xFFF59E0B);
    if (vs == 'REJECTED') return const Color(0xFFEF4444);
    return const Color(0xFFEF4444);
  }

  IconData _getStatusIcon() {
    if (_status == null) return Icons.help_outline_rounded;
    final vs = _status!.verificationStatus.toUpperCase();
    if (vs == 'VERIFIED') return Icons.verified_rounded;
    if (vs == 'DL_SUBMITTED') return Icons.pending_actions_rounded;
    return Icons.error_outline_rounded;
  }

  String _getStatusText() {
    if (_status == null) return 'Unknown';
    switch (_status!.verificationStatus.toUpperCase()) {
      case 'DL_SUBMITTED': return 'In Review';
      case 'VERIFIED': return 'Verified';
      case 'REJECTED': return 'Rejected';
      default: return 'Not Verified';
    }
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
                child: Icon(_getStatusIcon(), size: 56, color: statusColor),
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
              if (_status?.verificationStatus.toUpperCase() == 'NOT_VERIFIED' || _status?.verificationStatus.toUpperCase() == 'REJECTED')
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    context.push('/dl-verification');
                  },
                  child: const Text('Complete Verification'),
                ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  String _getStatusDescription() {
    if (_status == null) return 'No status information available.';
    final vs = _status!.verificationStatus.toUpperCase();
    if (vs == 'VERIFIED') {
      return 'Congratulations! You are now a verified partner. You can start accepting ride requests and grow your earnings.';
    }
    if (vs == 'DL_SUBMITTED') {
      return 'We have received your documents. Our team is currently reviewing them. Usually, this takes 24-48 hours.';
    }
    if (vs == 'REJECTED') {
      return 'Unfortunately, your verification was not successful. Please try again.';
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
            Text('Oops! Something went wrong', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Text(_errorMessage!, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600], height: 1.5)),
            const SizedBox(height: 32),
            SizedBox(
              width: 200,
              child: ElevatedButton.icon(
                onPressed: _loadAllData,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: const Text('Retry'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

