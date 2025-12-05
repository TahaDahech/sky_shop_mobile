import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// iOS-style back button widget
class IOSBackButton extends StatelessWidget {
  final Color? color;
  final VoidCallback? onPressed;

  const IOSBackButton({
    super.key,
    this.color,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final defaultColor = color ?? const Color(0xFF4A9FCC); // App brand color
    final canPop = Navigator.canPop(context);
    
    if (!canPop) {
      return const SizedBox.shrink();
    }
    
    return CupertinoButton(
      padding: const EdgeInsets.only(left: 8, right: 8),
      minSize: 0,
      onPressed: onPressed ?? () => Navigator.of(context).pop(),
      child: Icon(
        CupertinoIcons.chevron_left,
        color: defaultColor,
        size: 28,
      ),
    );
  }
}

/// Custom AppBar with iOS-style back button
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? title;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final Color? backButtonColor;
  final bool automaticallyImplyLeading;
  final double? elevation;
  final Widget? leading;
  final IconThemeData? iconTheme;
  final TextStyle? titleTextStyle;

  const CustomAppBar({
    super.key,
    this.title,
    this.actions,
    this.backgroundColor,
    this.backButtonColor,
    this.automaticallyImplyLeading = true,
    this.elevation = 0,
    this.leading,
    this.iconTheme,
    this.titleTextStyle,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? Colors.white,
      elevation: elevation ?? 0,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading ??
          (automaticallyImplyLeading
              ? IOSBackButton(color: backButtonColor ?? const Color(0xFF4A9FCC))
              : null),
      title: title,
      actions: actions,
      iconTheme: iconTheme ?? const IconThemeData(color: Color(0xFF1E293B)),
      titleTextStyle: titleTextStyle ??
          const TextStyle(
            color: Color(0xFF1E293B),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

