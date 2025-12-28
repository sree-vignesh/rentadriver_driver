import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentadriver_companion/core/api/api_client.dart';
import 'package:rentadriver_companion/core/storage/secure_storage.dart';
import 'package:rentadriver_companion/features/auth/otp_input_screen.dart';
import 'package:rentadriver_companion/features/auth/phone_input_screen.dart';
import 'package:rentadriver_companion/features/home/home_service.dart';
import 'package:rentadriver_companion/features/home/home_screen.dart';
import 'package:rentadriver_companion/features/home/ride_history_screen.dart';
import 'package:rentadriver_companion/features/profile/profile_input_screen.dart';
import 'package:rentadriver_companion/pages/dl_verification_page.dart';

/// Provider for GoRouter
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/phone',
    redirect: (context, state) async {
      final secureStorage = SecureStorage();
      final token = await secureStorage.getToken();
      final isAuthenticated = token != null;

      final isGoingToAuth = state.matchedLocation == '/phone' || 
                             state.matchedLocation == '/otp';
      
      // If not authenticated and trying to access protected routes
      if (!isAuthenticated && !isGoingToAuth) {
        return '/phone';
      }

      // If authenticated and on auth screens, check driver status
      if (isAuthenticated && isGoingToAuth) {
        try {
          final homeService = HomeService(
            apiClient: ApiClient(secureStorage: secureStorage),
          );
          await homeService.getStatus();
          return '/home'; // Token is valid, go to home
        } catch (e) {
          // Token invalid, clear and stay on phone
          await secureStorage.deleteToken();
          return '/phone';
        }
      }

      return null; // No redirect
    },
    routes: [
      GoRoute(
        path: '/phone',
        builder: (context, state) => const PhoneInputScreen(),
      ),
      GoRoute(
        path: '/otp',
        builder: (context, state) {
          final phoneNumber = state.extra as String?;
          if (phoneNumber == null) {
            return const PhoneInputScreen();
          }
          return OtpInputScreen(phoneNumber: phoneNumber);
        },
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileInputScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/dl-verification',
        builder: (context, state) => const DlVerificationPage(),
      ),
      GoRoute(
        path: '/ride-history',
        builder: (context, state) => const RideHistoryScreen(),
      ),
    ],
    errorBuilder: (context, state) {
      final theme = Theme.of(context);
      return Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.error_outline_rounded,
                      size: 64,
                      color: Colors.redAccent,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Page Not Found',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'The page "${state.matchedLocation}" could not be found. Please check the URL or return home.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600], height: 1.5),
                  ),
                  const SizedBox(height: 48),
                  SizedBox(
                    width: 200,
                    child: ElevatedButton.icon(
                      onPressed: () => context.go('/phone'),
                      icon: const Icon(Icons.home_rounded, size: 20),
                      label: const Text('Go Home'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
});
