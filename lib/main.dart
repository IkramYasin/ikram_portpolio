import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'pages/portfolio_page.dart';
import 'screens/admin/admin_screen.dart';
import 'screens/admin/login_screen.dart';
import 'services/portfolio_store.dart';
import 'theme/app_theme.dart';
import 'widgets/common.dart';
import 'widgets/site_header.dart';

const String kAdminEmail = 'ikramyaseenbaloch64@gmail.com';

String _routeForPath(String path) {
  final normalized = path.length > 1 && path.endsWith('/')
      ? path.substring(0, path.length - 1)
      : path;
  if (normalized == '/admin' || kNavRoutes.contains(normalized)) {
    return normalized;
  }
  return '/';
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) usePathUrlStrategy();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(const Duration(seconds: 5));
  } catch (_) {
    // Keep the built-in portfolio usable if Firebase initialization fails.
  }
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key, this.store});

  final PortfolioStore? store;

  @override
  Widget build(BuildContext context) {
    final activeStore = store ?? PortfolioStore();

    return ChangeNotifierProvider<PortfolioStore>.value(
      value: activeStore,
      child: Consumer<PortfolioStore>(
        builder: (context, store, child) {
          final about = store.portfolioData.about;
          final name = about.name.trim();
          final profession = about.profession.trim();
          final title = name.isEmpty
              ? 'Portfolio'
              : '$name | ${profession.isEmpty ? 'Portfolio' : '$profession Portfolio'}';
          return MaterialApp(
            title: title,
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            initialRoute: _routeForPath(Uri.base.path),
            onGenerateInitialRoutes: (initialRoute) => [
              _generateRoute(RouteSettings(name: initialRoute)),
            ],
            onGenerateRoute: _generateRoute,
            onUnknownRoute: _generateRoute,
          );
        },
      ),
    );
  }

  Route<void> _generateRoute(RouteSettings settings) {
    final name = _routeForPath(settings.name ?? '/');
    if (name == '/admin') {
      return MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/admin'),
        builder: (_) => const _AdminRouteGate(),
      );
    }
    return MaterialPageRoute<void>(
      settings: RouteSettings(name: name),
      builder: (_) => PortfolioPage(initialIndex: kNavRoutes.indexOf(name)),
    );
  }
}

class _AdminRouteGate extends StatelessWidget {
  const _AdminRouteGate();

  @override
  Widget build(BuildContext context) {
    if (Firebase.apps.isEmpty) {
      return const _AdminStatusScreen(
        icon: Icons.cloud_off_outlined,
        title: 'Authentication Unavailable',
        message:
            'Firebase did not initialize in this environment. Admin access requires an active Firebase connection.',
      );
    }

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user == null) {
          return const LoginScreen();
        }

        final email = (user.email ?? '').trim().toLowerCase();
        if (email != kAdminEmail) {
          return _AdminStatusScreen(
            icon: Icons.lock_outline,
            title: 'Unauthorized Account',
            message:
                'Signed in as ${user.email ?? "unknown"}, which does not have admin permissions for this portfolio.',
            actionLabel: 'Sign Out & Switch Account',
            onAction: () => FirebaseAuth.instance.signOut(),
          );
        }

        return const AdminScreen();
      },
    );
  }
}

class _AdminStatusScreen extends StatelessWidget {
  const _AdminStatusScreen({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Panel(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.danger.o(.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.danger.o(.3)),
                    ),
                    child: Icon(icon, size: 28, color: AppColors.danger),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    title,
                    style: AppText.display(size: 20, weight: FontWeight.w700),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    message,
                    style: AppText.body(size: 13, color: AppColors.muted),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  if (actionLabel != null && onAction != null) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: onAction,
                        child: Text(actionLabel!),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () =>
                          Navigator.of(context).pushReplacementNamed('/'),
                      child: const Text('Back to Portfolio'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
