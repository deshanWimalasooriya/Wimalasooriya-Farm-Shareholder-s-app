import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../utils/app_snackbar.dart';
import 'login_screen.dart';
import 'pending_verification_screen.dart';
import 'shareholder_shell.dart';

class AuthWrapper extends StatefulWidget {
  static final ValueNotifier<bool> registrationInProgress =
      ValueNotifier<bool>(false);

  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _signingOut = false;

  bool _isAllowedRole(String role) {
    final lower = role.toLowerCase();
    return lower.contains('shareholder') ||
        lower.contains('investor') ||
        lower.contains('admin');
  }

  Future<void> _forceSignOut(BuildContext context, String message) async {
    if (_signingOut) return;
    _signingOut = true;
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    if (context.mounted) {
      AppSnackBar.showError(context, message);
    }
    if (mounted) {
      setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnap) {
        if (authSnap.connectionState == ConnectionState.waiting) {
          return const _LoadingSplash();
        }

        final user = authSnap.data;
        if (user == null) {
          return ShareholderLoginScreen(
            onLoginSuccess: () => setState(() {}),
          );
        }

        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots(),
          builder: (context, userDocSnap) {
            if (userDocSnap.connectionState == ConnectionState.waiting) {
              return const _LoadingSplash();
            }

            if (userDocSnap.hasError) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _forceSignOut(
                  context,
                  'Unable to verify your investor profile. Please sign in again.',
                );
              });
              return ShareholderLoginScreen(
                onLoginSuccess: () => setState(() {}),
              );
            }

            final userData = userDocSnap.data?.data();
            final role = userData?['role']?.toString() ?? '';
            final lowerRole = role.toLowerCase();
            final status = userData?['status']?.toString().toLowerCase() ?? '';

            // Wait for users/{uid} write to complete while registration is active.
            if (userData == null) {
              return ValueListenableBuilder<bool>(
                valueListenable: AuthWrapper.registrationInProgress,
                builder: (context, isRegistering, _) {
                  if (isRegistering) {
                    return const _LoadingSplash();
                  }
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _forceSignOut(
                      context,
                      'Access Denied: Registered Shareholder account required.',
                    );
                  });
                  return ShareholderLoginScreen(
                    onLoginSuccess: () => setState(() {}),
                  );
                },
              );
            }

            if (lowerRole == 'revoked' || status == 'deleted') {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _forceSignOut(
                  context,
                  'Your shareholder access has been removed by the Administrator.',
                );
              });
              return ShareholderLoginScreen(
                onLoginSuccess: () => setState(() {}),
              );
            }

            if (!_isAllowedRole(role)) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _forceSignOut(
                  context,
                  'Access Denied: Registered Shareholder account required.',
                );
              });
              return ShareholderLoginScreen(
                onLoginSuccess: () => setState(() {}),
              );
            }

            final isAdmin = lowerRole.contains('admin');

            // Listen to shareholders/{uid} in real time; new accounts without
            // a shareholder doc yet see the Pending Verification view until Admin
            // creates their shareholding record.
            return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('shareholders')
                  .doc(user.uid)
                  .snapshots(),
              builder: (context, holderSnap) {
                if (holderSnap.connectionState == ConnectionState.waiting) {
                  return const _LoadingSplash();
                }

                if (!isAdmin &&
                    (holderSnap.hasError ||
                        !holderSnap.hasData ||
                        !(holderSnap.data?.exists ?? false))) {
                  final registeredName = (userData['name'] ??
                          userData['fullName'] ??
                          user.displayName ??
                          '')
                      .toString();
                  final registeredEmail =
                      (userData['email'] ?? user.email ?? '').toString();
                  final registeredPhone =
                      (userData['phone'] ?? '').toString();

                  return PendingVerificationScreen(
                    name: registeredName,
                    email: registeredEmail,
                    phone: registeredPhone,
                    onSignOut: () async {
                      await FirebaseAuth.instance.signOut();
                      if (mounted) setState(() {});
                    },
                  );
                }

                return ShareholderShell(
                  uid: user.uid,
                  email: user.email ?? '',
                  isAdminPreview: isAdmin,
                  onSignOut: () async {
                    await FirebaseAuth.instance.signOut();
                    if (mounted) setState(() {});
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

class _LoadingSplash extends StatelessWidget {
  const _LoadingSplash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.darkPrimaryGold),
            SizedBox(height: 16),
            Text(
              'Loading Investor Portal...',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
