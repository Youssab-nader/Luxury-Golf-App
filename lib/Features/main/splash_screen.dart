import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/Features/Auth/Controllers/auth_controller.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigation();
  }

  Future<void> _navigation() async {
    final auth = context.read<AuthController>();
    final sessionFuture = auth.restoreSession();
    await Future.delayed(const Duration(milliseconds: 1200));
    final session = await sessionFuture;
    if (!mounted) return;

    if (session != null) {
      if (session.isEmployee) {
        context.goNamed(AppRouts.adminsHome);
      } else {
        context.goNamed(AppRouts.main);
      }
      return;
    }

    context.goNamed(AppRouts.getSrarted);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: Image.asset('assets/images/Splash.png', fit: BoxFit.cover),
      ),
    );
  }
}
