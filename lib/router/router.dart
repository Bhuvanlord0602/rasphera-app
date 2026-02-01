import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/auth/otp_login_screen.dart';
import '../screens/auth/otp_signup_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/dashboards/family_member_screen.dart';
import '../screens/dashboards/caregiver_screen.dart';
import '../screens/dashboards/admin_screen.dart';

final goRouter = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) async {
    final authProvider = context.read<AuthProvider>();

    if (authProvider.loading) {
      return '/splash';
    }

    if (!authProvider.isAuthenticated) {
      if (state.matchedLocation != '/login' && 
          state.matchedLocation != '/signup' &&
          state.matchedLocation != '/otp-login' &&
          state.matchedLocation != '/otp-signup' &&
          state.matchedLocation != '/forgot-password') {
        return '/login';
      }
      return null;
    }

    if (state.matchedLocation == '/login' ||
        state.matchedLocation == '/signup' ||
        state.matchedLocation == '/otp-login' ||
        state.matchedLocation == '/otp-signup' ||
        state.matchedLocation == '/splash') {
      return '/home';
    }

    return null;
  },
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => LoginScreen(),
    ),
    GoRoute(
      path: '/otp-login',
      builder: (context, state) => OTPLoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => SignupScreen(),
    ),
    GoRoute(
      path: '/otp-signup',
      builder: (context, state) => OTPSignupScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) {
        final authProvider = context.watch<AuthProvider>();

        switch (authProvider.userRole) {
          case 'Family Member':
            return FamilyMemberScreen();
          case 'Caregiver':
            return CaregiverScreen();
          case 'Researcher/Admin':
            return AdminScreen();
          default:
            return FamilyMemberScreen();
        }
      },
    ),
  ],
);
