import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/extensions/responsive_extension.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/buttons/app_back_button.dart';
import '../../../../core/widgets/inputs/custom_text_field.dart';
import '../../../../core/widgets/loaders/custom_loader.dart';
import '../providers/auth_provider.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final authProvider = context.read<AuthProvider>();
    authProvider.clearError();

    if (!_formKey.currentState!.validate()) return;

    final ok = await authProvider.signup(
      name: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (ok && mounted) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RouteNames.home);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Stack(
        children: [
          // Top Food Backdrop Header
          SizedBox(
            height: 220.h,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  AppAssets.foodBackdrop,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: AppColors.accent),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.accent.withValues(alpha: 0.65),
                        (isDark ? AppColors.darkBackground : AppColors.lightBackground)
                            .withValues(alpha: 0.94),
                        isDark ? AppColors.darkBackground : AppColors.lightBackground,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppBackButton(),
                      18.ht,

                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(11.r),
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accent.withValues(alpha: 0.25),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.person_add_alt_1_rounded,
                              color: Colors.white,
                              size: 24.sp,
                            ),
                          ),
                          14.wt,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Create Account',
                                  style: TextStyle(
                                    fontSize: 23.sp,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? AppColors.darkText : AppColors.lightText,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                2.ht,
                                Text(
                                  'Track your ethical scans and saved history',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      22.ht,

                      Container(
                        padding: EdgeInsets.all(22.r),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isDark ? AppColors.darkBorder : AppColors.border,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (authProvider.errorMessage != null) ...[
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(12.r),
                                  decoration: BoxDecoration(
                                    color: AppColors.boycottLight,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.boycott.withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.error_outline_rounded,
                                        color: AppColors.boycott,
                                        size: 18.sp,
                                      ),
                                      8.wt,
                                      Expanded(
                                        child: Text(
                                          authProvider.errorMessage!,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.boycott,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                16.ht,
                              ],

                              CustomTextField(
                                controller: _nameController,
                                title: 'Full Name',
                                hint: 'Enter your name',
                                prefixIcon: Icons.person_outline_rounded,
                                fieldType: TextFieldType.name,
                                keyboardType: TextInputType.name,
                                borderRadius: 14,
                              ),

                              16.ht,

                              CustomTextField(
                                controller: _emailController,
                                title: 'Email Address',
                                hint: 'you@example.com',
                                prefixIcon: Icons.mail_outline_rounded,
                                fieldType: TextFieldType.email,
                                keyboardType: TextInputType.emailAddress,
                                borderRadius: 14,
                              ),

                              16.ht,

                              CustomTextField(
                                controller: _passwordController,
                                title: 'Password',
                                hint: 'Min 6 chars (A-Z, a-z, 0-9)',
                                prefixIcon: Icons.lock_outline_rounded,
                                fieldType: TextFieldType.password,
                                obscureText: _obscurePassword,
                                borderRadius: 14,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 20.sp,
                                    color: isDark
                                        ? AppColors.darkSubText
                                        : AppColors.lightSubText,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),

                              16.ht,

                              CustomTextField(
                                controller: _confirmPasswordController,
                                title: 'Confirm Password',
                                hint: 'Re-enter your password',
                                prefixIcon: Icons.verified_user_outlined,
                                obscureText: _obscureConfirm,
                                borderRadius: 14,
                                customValidator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please confirm your password';
                                  }
                                  if (value != _passwordController.text) {
                                    return 'Passwords do not match';
                                  }
                                  return null;
                                },
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureConfirm
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 20.sp,
                                    color: isDark
                                        ? AppColors.darkSubText
                                        : AppColors.lightSubText,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscureConfirm = !_obscureConfirm;
                                    });
                                  },
                                ),
                              ),

                              24.ht,

                              SizedBox(
                                width: double.infinity,
                                height: 52.h,
                                child: ElevatedButton(
                                  onPressed: authProvider.isLoading ? null : _submit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: authProvider.isLoading
                                      ? const CustomLoader(size: 22, color: Colors.white)
                                      : Text(
                                          'Create Account',
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      20.ht,

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: isDark ? AppColors.darkSubText : AppColors.lightSubText,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              authProvider.clearError();
                              context.pushReplacement(RouteNames.login);
                            },
                            child: Text(
                              'Sign In',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.accentMedium,
                              ),
                            ),
                          ),
                        ],
                      ),
                      16.ht,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
