import 'package:flutter/material.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/widgets/slash_background.dart';
import '../../../core/widgets/zochil_logo.dart';
import '../../../core/widgets/z_button.dart';
import '../../../core/widgets/z_input.dart';
import '../../../core/constants/app_strings.dart';
import '../models/login_credentials.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _email.text.trim();
    final pass = _pass.text;
    if (email.isEmpty || pass.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final session = await AppServices.authRepository.login(
        LoginCredentials(email: email, password: pass),
      );
      AppServices.api.setToken(session.token);

      var profile = session.inspector;
      try {
        profile = await AppServices.authRepository.getMe();
      } on ApiException catch (e) {
        if (e.isUnauthorized) rethrow;
        // Login response has the inspector identity; stats can refresh later.
      } catch (_) {
        // Login response has the inspector identity; stats can refresh later.
      }

      AppServices.auth.setSession(
        token: session.token,
        profile: profile,
        expiresAt: session.expiresAt,
      );
      await AppServices.sessionStorage.save(
        token: session.token,
        expiresAt: session.expiresAt,
      );
      AppServices.sync.start();
      // GoRouter's refreshListenable redirects /login → /events automatically.
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.isUnauthorized
              ? 'Нэвтрэх мэдээлэл буруу байна'
              : 'Холбогдоход алдаа гарлаа';
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Холбогдоход алдаа гарлаа';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Purple header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 280,
            child: ClipRect(
              child: SlashBackground(
                child: Positioned(
                  top: 70,
                  left: 24,
                  right: 24,
                  child: const ZochilLogo(height: 22, light: true),
                ),
              ),
            ),
          ),
          // White sheet
          Positioned(
            top: 200,
            left: 0,
            right: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
                boxShadow: ZShadows.sheet,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(S.loginGreeting, style: ZText.h1()),
                    const SizedBox(height: 10),
                    Text(S.loginSub, style: ZText.body(color: ZColors.mute)),
                    const SizedBox(height: 24),
                    ZInput(
                      label: S.labelEmail,
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    ZInput(
                      label: S.labelPassword,
                      controller: _pass,
                      obscure: _obscure,
                      trailing: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: ZColors.mute,
                          size: 22,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_error != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: ZColors.red.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: ZColors.red.withOpacity(0.18),
                          ),
                        ),
                        child: Text(
                          _error!,
                          style: ZText.body(color: ZColors.redDk),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Opacity(
                      opacity: _loading ? 0.7 : 1.0,
                      child: ZButton(
                        label: _loading ? 'Нэвтэрч байна...' : S.loginBtn,
                        onTap: _loading ? null : _login,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.shield_outlined,
                          color: ZColors.mute,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(S.secureNote, style: ZText.caption()),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
