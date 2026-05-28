import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/widgets/z_button.dart';

enum ResultTone { green, amber, red }

/// Computes 1–2 letter initials from a display name.
/// Handles hyphenated Mongolian names, e.g. "Бат-Эрдэнэ Б." → "БЭ".
String resolveInitials(String name) {
  final parts = name
      .replaceAll('.', ' ')
      .split(RegExp(r'[\s\-]+'))
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();
  return parts.isEmpty ? '?' : parts;
}

/// Formats an ISO-8601 UTC string to "HH:MM:SS · D/M" in local time.
String formatIsoTime(String iso) {
  if (iso.isEmpty) return '—';
  try {
    final dt = DateTime.parse(iso).toLocal();
    final hms = '${_pad(dt.hour)}:${_pad(dt.minute)}:${_pad(dt.second)}';
    return '$hms · ${dt.day}/${dt.month}';
  } catch (_) {
    return iso;
  }
}

String _pad(int n) => n.toString().padLeft(2, '0');

class ResultBase extends StatelessWidget {
  const ResultBase({
    super.key,
    required this.tone,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.ticket,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onPrimary,
    required this.onSecondary,
    required this.eventName,
  });

  final ResultTone tone;
  final Widget icon;
  final String title;
  final String subtitle;
  final Widget ticket;
  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;
  final String eventName;

  _Palette get _pal => switch (tone) {
    ResultTone.green => _Palette(
      bg: const Color(0xFF003D2A),
      accent: ZColors.green,
    ),
    ResultTone.amber => _Palette(
      bg: const Color(0xFF3D2603),
      accent: ZColors.amber,
    ),
    ResultTone.red => _Palette(
      bg: const Color(0xFF3D0A18),
      accent: ZColors.red,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final pal = _pal;
    return Scaffold(
      backgroundColor: pal.bg,
      body: Stack(
        children: [
          // Radial halo
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.5),
                  radius: 0.8,
                  colors: [pal.accent.withOpacity(0.35), Colors.transparent],
                  stops: const [0.0, 1.0],
                ),
              ),
            ),
          ),
          // Top bar
          Positioned(
            top: 60,
            left: 16,
            right: 16,
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: BackButton(
                      color: Colors.white,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        eventName,
                        style: ZText.subSemibold(color: Colors.white),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Icon circle
          Positioned(
            top: 130,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 132,
                height: 132,
                decoration: BoxDecoration(
                  color: pal.accent,
                  shape: BoxShape.circle,
                  boxShadow: ZShadows.resultIcon(pal.accent),
                ),
                child: Center(child: icon),
              ),
            ),
          ),
          // Title + subtitle
          Positioned(
            top: 286,
            left: 32,
            right: 32,
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: ZText.h1(color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: ZText.body(color: Colors.white.withOpacity(0.7)),
                ),
              ],
            ),
          ),
          // Ticket card
          Positioned(
            top: 408,
            left: 16,
            right: 16,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 60,
                        offset: const Offset(0, 24),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(18),
                  child: ticket,
                ),
                // Perforation holes
                Positioned(
                  left: -8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: pal.bg,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: -8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: pal.bg,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // CTAs
          Positioned(
            bottom: 38,
            left: 16,
            right: 16,
            child: Column(
              children: [
                ZButton(
                  label: primaryLabel,
                  onTap: onPrimary,
                  color: pal.accent,
                  foreground: tone == ResultTone.amber
                      ? ZColors.ink
                      : Colors.white,
                  icon: Icon(
                    Icons.arrow_forward,
                    color: tone == ResultTone.amber
                        ? ZColors.ink
                        : Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onSecondary,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: Colors.white.withOpacity(0.16)),
                      backgroundColor: Colors.white.withOpacity(0.10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      secondaryLabel,
                      style: ZText.bodySemibold(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared label-value row used inside all ticket cards.
class ResultTicketRow extends StatelessWidget {
  const ResultTicketRow({
    super.key,
    required this.label,
    required this.value,
    this.mono = false,
    this.mute = false,
  });

  final String label;
  final String value;
  final bool mono;
  final bool mute;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label.toUpperCase(),
            style: ZText.labelSm().copyWith(letterSpacing: 0.6),
          ),
          Text(
            value,
            style: mono
                ? ZText.code(
                    color: mute ? ZColors.mute : ZColors.ink,
                  ).copyWith(fontSize: 14)
                : ZText.subSemibold(color: mute ? ZColors.mute : ZColors.ink),
          ),
        ],
      ),
    );
  }
}

class _Palette {
  const _Palette({required this.bg, required this.accent});
  final Color bg;
  final Color accent;
}
