import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../models/app_user.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';
import 'user_home_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {

        // ── Loading ──────────────────────────────────────────────
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _SplashLoader();
        }

        // ── Not logged in → Login ────────────────────────────────
        if (!snapshot.hasData || snapshot.data == null) {
          return const LoginScreen();
        }

        // ── Logged in → check role ───────────────────────────────
        final uid = snapshot.data!.uid;
        return FutureBuilder<AppUser?>(
          future: authService.getAppUser(uid),
          builder: (context, userSnap) {

            if (userSnap.connectionState == ConnectionState.waiting) {
              return const _SplashLoader();
            }

            final appUser = userSnap.data;

            if (appUser == null) {
              // User doc not found — log out and go to login
              authService.logout();
              return const LoginScreen();
            }

            // ── Route by role ──────────────────────────────────
            if (appUser.isManager) {
              return const DashboardScreen();
            } else {
              return UserHomeScreen(appUser: appUser);
            }
          },
        );
      },
    );
  }
}

class _SplashLoader extends StatelessWidget {
  const _SplashLoader();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFFFF8F5),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFFFF6B35)),
            SizedBox(height: 16),
            Text(
              'Khana Hub',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF6B35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}