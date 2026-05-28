import 'package:flutter/material.dart';
import '../../../core/models/user_profile.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/z_pill.dart';
import '../../../core/constants/app_strings.dart';
import '../models/profile_overview.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Show cached profile immediately, refresh stats in the background.
  ProfileOverview? _overview;

  @override
  void initState() {
    super.initState();
    final cachedProfile = AppServices.auth.profile;
    _overview = cachedProfile == null
        ? null
        : ProfileOverview.fromProfile(cachedProfile);
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final overview = await AppServices.profileRepository.getProfile();
      AppServices.auth.updateProfile(overview.profile);
      if (mounted) setState(() => _overview = overview);
    } catch (_) {
      // Keep showing the cached profile — stats may be stale but still useful.
    }
  }

  @override
  Widget build(BuildContext context) {
    final overview = _overview;
    if (overview == null) {
      return const Scaffold(
        backgroundColor: ZColors.bg,
        body: Center(child: CircularProgressIndicator(color: ZColors.purple)),
      );
    }
    final profile = overview.profile;

    return Scaffold(
      backgroundColor: ZColors.bg,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                _ProfileHeader(
                  profile: profile,
                  role: overview.role,
                  status: overview.status,
                ),
                Positioned(
                  bottom: -54,
                  left: 16,
                  right: 16,
                  child: _StatsCard(stats: profile.stats),
                ),
              ],
            ),
            const SizedBox(height: 74),
            _SettingsList(settings: overview.settings),
            const SizedBox(height: 16),
            _LogoutButton(),
            const SizedBox(height: 16),
            Text(
              'Zochil Inspector · v1.0.0 (0)',
              style: ZText.caption(color: ZColors.muteLt),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.profile,
    required this.role,
    required this.status,
  });

  final UserProfile profile;
  final String role;
  final String status;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final statusLabel = status == 'active' ? S.profileActive : status;
    return Container(
      padding: EdgeInsets.fromLTRB(20, topPad + 20, 20, 80),
      color: ZColors.purple,
      child: Row(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [ZColors.pink, ZColors.yellow],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.4),
                width: 3,
              ),
            ),
            child: Center(
              child: Text(
                profile.initials,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  style: ZText.title(
                    color: Colors.white,
                  ).copyWith(fontSize: 20, letterSpacing: -0.4),
                ),
                const SizedBox(height: 2),
                Text(
                  '$role - ${profile.displayId}',
                  style: ZText.sub(color: Colors.white.withOpacity(0.7)),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    ZPill(
                      label: statusLabel,
                      tone: ZPillTone.white,
                      icon: Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: ZColors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ZPill(label: profile.gate, tone: ZPillTone.white),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.stats});
  final InspectorStats stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ZColors.line),
        boxShadow: [
          BoxShadow(
            color: ZColors.ink.withOpacity(0.10),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(S.todayWork.toUpperCase(), style: ZText.label()),
              Text(
                'Сүүлийн 24ц →',
                style: ZText.subSemibold(color: ZColors.purple),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final s in [
                (
                  '${stats.todayScans}',
                  'Шалгасан',
                  ZColors.purple,
                  ZColors.purple.withOpacity(0.08),
                ),
                (
                  '${stats.validToday}',
                  S.filterValid,
                  ZColors.pink,
                  ZColors.pink.withOpacity(0.08),
                ),
                (
                  '${stats.successRate}%',
                  'Амжилт',
                  const Color(0xFFA86200),
                  ZColors.amber.withOpacity(0.10),
                ),
              ])
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: s.$4,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.$1, style: ZText.numeric(color: s.$3, size: 22)),
                        const SizedBox(height: 2),
                        Text(s.$2, style: ZText.labelSm()),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsList extends StatelessWidget {
  const _SettingsList({required this.settings});

  final ProfileSettings settings;

  @override
  Widget build(BuildContext context) {
    final items = [
      (S.settingLang, settings.language, ZColors.purple),
      (S.settingTheme, settings.theme, ZColors.pink),
      (
        S.settingHaptic,
        settings.hapticsEnabled ? 'Идэвхтэй' : 'Идэвхгүй',
        ZColors.yellow,
      ),
      (S.settingApi, settings.apiEnvironment, ZColors.green),
    ];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ZColors.line),
      ),
      child: Column(
        children: items.indexed.map((pair) {
          final (i, item) = pair;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: item.$3,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(item.$1, style: ZText.bodyMedium())),
                    Text(item.$2, style: ZText.sub()),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_ios,
                      color: ZColors.muteLt,
                      size: 14,
                    ),
                  ],
                ),
              ),
              if (i < items.length - 1) const Divider(height: 1, indent: 36),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _LogoutButton extends StatefulWidget {
  @override
  State<_LogoutButton> createState() => _LogoutButtonState();
}

class _LogoutButtonState extends State<_LogoutButton> {
  bool _loggingOut = false;

  Future<void> _logout() async {
    if (_loggingOut) return;

    setState(() => _loggingOut = true);
    AppServices.sync.stop();

    try {
      await AppServices.authRepository.logout();
    } finally {
      await AppServices.sessionStorage.clear();
      AppServices.api.clearToken();
      AppServices.auth.clear();
      // GoRouter's refreshListenable redirects to /login automatically.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 54,
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: _loggingOut ? null : _logout,
          icon: const Icon(Icons.logout_outlined, color: ZColors.red, size: 18),
          label: Text(
            _loggingOut ? 'Гарч байна...' : S.logout,
            style: ZText.bodySemibold(color: ZColors.red),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: ZColors.red,
            side: const BorderSide(color: ZColors.line),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: Colors.white,
          ),
        ),
      ),
    );
  }
}
