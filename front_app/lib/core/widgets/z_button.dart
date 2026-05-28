import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';

/// Primary full-width CTA button (ZButton from design).
class ZButton extends StatelessWidget {
  const ZButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = ZColors.purple,
    this.foreground = Colors.white,
    this.icon,
    this.wide = true,
    this.height = 56.0,
  });

  final String label;
  final VoidCallback? onTap;
  final Color color;
  final Color foreground;
  final Widget? icon;
  final bool wide;
  final double height;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: ZShadows.button(color),
      ),
      child: SizedBox(
        height: height,
        width: wide ? double.infinity : null,
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[icon!, const SizedBox(width: 10)],
                  Text(
                    label,
                    style: GoogleFonts.onest(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: foreground,
                      letterSpacing: -0.2,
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

/// Ghost secondary button (transparent with border).
class ZGhostButton extends StatelessWidget {
  const ZGhostButton({
    super.key,
    required this.label,
    required this.onTap,
    this.foreground = Colors.white,
    this.height = 48.0,
  });

  final String label;
  final VoidCallback? onTap;
  final Color foreground;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: foreground,
          side: BorderSide(color: foreground.withOpacity(0.16)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: foreground.withOpacity(0.10),
        ),
        child: Text(
          label,
          style: GoogleFonts.onest(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: foreground,
          ),
        ),
      ),
    );
  }
}
