import 'dart:ui';
import 'package:flutter/material.dart';

class DinoMenuStyle {
  static const Color primaryColor = Color(0xFF4CAF50); // Jungle Green
  static const Color secondaryColor = Color(0xFF212121); // Dark Grey
  static const Color accentColor = Color(0xFFFF9800); // Orange
  static const Color textColor = Colors.white;

  static const TextStyle titleStyle = TextStyle(
    fontFamily: 'Audiowide',
    fontSize: 50,
    color: textColor,
    shadows: [
      Shadow(
        blurRadius: 10.0,
        color: Colors.black,
        offset: Offset(2.0, 2.0),
      ),
      Shadow(
        blurRadius: 20.0,
        color: primaryColor,
        offset: Offset(0.0, 0.0),
      ),
    ],
  );

  static const TextStyle buttonTextStyle = TextStyle(
    fontFamily: 'Audiowide',
    fontSize: 24,
    color: textColor,
    shadows: [
      Shadow(
        blurRadius: 2.0,
        color: Colors.black,
        offset: Offset(1.0, 1.0),
      ),
    ],
  );

  static TextStyle get bodyTextStyle => const TextStyle(
        fontFamily: 'Game',
        fontSize: 18,
        color: Colors.white,
      );

  static TextStyle get titleTextStyle => const TextStyle(
        fontFamily: 'Game',
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      );
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final double opacity;
  final EdgeInsetsGeometry? padding;

  const GlassCard({
    super.key,
    required this.child,
    this.opacity = 0.8,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(opacity),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          padding: padding ?? const EdgeInsets.all(32),
          child: child,
        ),
      ),
    );
  }
}

class SmallGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;

  const SmallGlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.4), // Reduced opacity
            borderRadius: borderRadius ?? BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
              width: 1,
            ),
          ),
          padding: padding ??
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: child,
        ),
      ),
    );
  }
}

class GameButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;
  final Color? color;
  final IconData? icon;

  const GameButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      width: 250,
      height: 60,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color ?? DinoMenuStyle.primaryColor,
            (color ?? DinoMenuStyle.primaryColor).withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (color ?? DinoMenuStyle.primaryColor).withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                ],
                Text(
                  label,
                  style: DinoMenuStyle.buttonTextStyle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
