import 'custom_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({
    super.key,
    this.onBackPressed,
    this.size,
    this.color,
  });

  final VoidCallback? onBackPressed;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomIconButton(
      onPressed: onBackPressed ??
          () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
      icon: Icons.arrow_back_ios_new_rounded,
      size: size,
      iconColor: color,
    );
  }
}
