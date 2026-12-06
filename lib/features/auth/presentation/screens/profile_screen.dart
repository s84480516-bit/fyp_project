import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/buttons/app_back_button.dart';
import '../widgets/profile_view.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text(
          'Profile & Impact',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: const ProfileView(),
    );
  }
}
