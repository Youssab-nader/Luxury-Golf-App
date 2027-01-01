import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/Features/Auth/Controllers/auth_controller.dart';
import 'package:luxury_golf_app/core/Models/validations_config.dart';
import 'package:luxury_golf_app/core/Widgets/bottom_widget.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/Widgets/text_field_widget.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:luxury_golf_app/core/styles/app_styles.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        child: Container(
          width: MediaQuery.of(context).size.width,
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height,
          ),
          decoration: const BoxDecoration(gradient: AppColors.rGBlue),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const HightSpacing(hight: 63),
                Image.asset(
                  'assets/images/Logo.png',
                  width: 190.w,
                  height: 190.h,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Welcome to',
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xff111827),
                      ),
                    ),
                    Text(
                      ' Luxury Golf !',
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xff3257D1),
                      ),
                    ),
                  ],
                ),
                const HightSpacing(hight: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      TextFieldWidget(
                        labelText: 'Email (Employee / Admin)',
                        hintText: 'employee@luxurygolf.com',
                        textController: _emailController,
                        validationString: ValidationsConfig.emailValidation(),
                      ),
                      const HightSpacing(hight: 16),
                      TextFieldWidget(
                        isPassword: true,
                        labelText: 'Password',
                        hintText: '*********',
                        textController: _passwordController,
                        validationString: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Please enter your password';
                          }
                          return null;
                        },
                      ),
                      Align(
                        alignment: AlignmentGeometry.centerRight,
                        child: TextButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Contact super admin to reset employee password',
                                ),
                              ),
                            );
                          },
                          child: Text(
                            'Forget Password ?',
                            style: AppTextStyles.hyperTextStyle,
                          ),
                        ),
                      ),
                      const HightSpacing(hight: 20),
                      BottomWidget(
                        text: auth.isLoading ? 'Signing in...' : 'Login',
                        bottomWidth: 343.w,
                        bottomHight: 48.h,
                        onPressed: () {
                          if (!auth.isLoading) _handleEmployeeLogin();
                        },
                        backgroundColor: const Color(0xff3257D1),
                        r: 12,
                      ),
                      const HightSpacing(hight: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            width: 155.w,
                            child: const Divider(color: AppColors.black),
                          ),
                          Text(
                            'or',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.greyADA,
                            ),
                          ),
                          SizedBox(
                            width: 155.w,
                            child: const Divider(color: AppColors.black),
                          ),
                        ],
                      ),
                      const HightSpacing(hight: 20),
                      BottomWidget(
                        text: 'Continue with Google ',
                        bottomWidth: 343.w,
                        bottomHight: 48.h,
                        onPressed: () {
                          if (!auth.isLoading) _handleGoogleLogin();
                        },
                        svgIconPath: 'assets/icons/google_icon.svg',
                        backgroundColor: const Color(0xff094D67),
                      ),
                      const HightSpacing(hight: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Don’t have an account?',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xff6B7280),
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.pushNamed(AppRouts.signUp),
                            child: Text(
                              'Sign up',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xff3257D1),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const HightSpacing(hight: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleEmployeeLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    try {
      await context.read<AuthController>().loginEmployee(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      context.goNamed(AppRouts.adminsHome);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: $e')),
      );
    }
  }

  Future<void> _handleGoogleLogin() async {
    try {
      await context.read<AuthController>().loginWithGoogle();
      if (!mounted) return;
      context.goNamed(AppRouts.main);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Google Login failed: $e')),
      );
    }
  }
}
