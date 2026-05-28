import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../events/models/event.dart';
import '../models/scan_payload.dart';
import '../services/scanner_repository.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key, required this.event});

  final Event event;

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
    torchEnabled: false,
  );

  bool _scanning = false;
  bool _torchOn = false;
  String? _lastCode;
  DateTime? _lastAt;

  static const _dupWindow = Duration(seconds: 2);

  String get _eventLabel => '${widget.event.name} - ${widget.event.venue}';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final code = capture.barcodes.firstOrNull?.rawValue?.trim();
    if (code == null || code.isEmpty || _scanning) return;
    final now = DateTime.now();
    if (_lastCode == code &&
        _lastAt != null &&
        now.difference(_lastAt!) < _dupWindow) return;
    _lastCode = code;
    _lastAt = now;
    _doScan(code);
  }

  Future<void> _doScan(String code) async {
    setState(() => _scanning = true);
    await _controller.stop();
    try {
      final result = await AppServices.scannerRepository.scan(
        code,
        eventId: widget.event.id,
      );
      if (!mounted) return;

      if (result is PendingResult) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.alreadyQueued
                  ? '$code already queued'
                  : '$code ${S.pendingQueue}',
            ),
          ),
        );
        return;
      }

      await context.push(
        '/scanner/${_routeFor(result)}',
        extra: ScanPayload(result: result, eventName: _eventLabel),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Scan failed')),
      );
    } finally {
      if (mounted) {
        setState(() => _scanning = false);
        await _controller.start();
      }
    }
  }

  String _routeFor(ScanResult result) => switch (result) {
    ValidResult() => 'valid',
    UsedResult() => 'used',
    _ => 'invalid',
  };

  Future<void> _toggleTorch() async {
    await _controller.toggleTorch();
    if (mounted) setState(() => _torchOn = !_torchOn);
  }

  Future<void> _openCodeEntry() async {
    final tc = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(S.enterCode, style: ZText.title()),
            content: TextField(
              controller: tc,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(hintText: 'ZCL-A4-0012'),
              onSubmitted: (_) => Navigator.of(ctx).pop(tc.text),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(tc.text),
                child: Text(S.enterCode),
              ),
            ],
          ),
    );
    tc.dispose();
    final c = code?.trim();
    if (c == null || c.isEmpty) return;
    await _doScan(c);
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return _WebScannerFallback(
        event: widget.event,
        onScan: _doScan,
        onBack: () => context.pop(),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final scanWindow = Rect.fromCenter(
            center: Offset(
              constraints.maxWidth / 2,
              constraints.maxHeight * 0.42,
            ),
            width: 260,
            height: 260,
          );

          return Stack(
            children: [
              MobileScanner(
                controller: _controller,
                onDetect: _onDetect,
                overlayBuilder: (ctx, _) => Stack(
                  children: [
                    ScanWindowOverlay(
                      controller: _controller,
                      scanWindow: scanWindow,
                      borderColor: ZColors.yellow,
                      borderRadius: BorderRadius.circular(16),
                      borderWidth: 3,
                      borderStrokeCap: StrokeCap.round,
                      color: Colors.black.withOpacity(0.5),
                    ),
                    Positioned(
                      top: scanWindow.bottom + 24,
                      left: 0,
                      right: 0,
                      child: Column(
                        children: [
                          Text(
                            _scanning ? 'Scanning...' : S.scanHint,
                            textAlign: TextAlign.center,
                            style: ZText.title(color: Colors.white),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            S.scanHintSub,
                            textAlign: TextAlign.center,
                            style: ZText.sub(
                              color: Colors.white.withOpacity(0.55),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                errorBuilder:
                    (ctx, error) => ColoredBox(
                      color: Colors.black,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.no_photography_outlined,
                              color: Colors.white54,
                              size: 56,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              error.errorCode ==
                                      MobileScannerErrorCode
                                          .permissionDenied
                                  ? 'Камерын зөвшөөрөл байхгүй'
                                  : 'Камер ажиллахгүй байна',
                              style: const TextStyle(color: Colors.white70),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              error.errorCode ==
                                      MobileScannerErrorCode
                                          .permissionDenied
                                  ? 'Тохиргоо → Апп → Камер идэвхжүүлнэ үү'
                                  : error.errorCode.name,
                              style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            TextButton(
                              onPressed: () => _controller.start(),
                              child: const Text(
                                'Дахин оролдох',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ),
              // Top bar
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      _GlassBtn(
                        onTap: () => context.pop(),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _GlassBtn(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: ZColors.green,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: ZColors.green.withOpacity(0.4),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  _eventLabel,
                                  style: ZText.subSemibold(
                                    color: Colors.white,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _GlassBtn(
                        onTap: _toggleTorch,
                        child: Icon(
                          _torchOn ? Icons.flash_on : Icons.flash_off,
                          color: _torchOn ? ZColors.yellowLt : Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Stats panel
              Positioned(
                bottom: 32,
                left: 16,
                right: 16,
                child: _StatsPanel(
                  event: widget.event,
                  scanning: _scanning,
                  onCodeEntry: _openCodeEntry,
                ),
              ),
              // Offline banner
              AnimatedBuilder(
                animation: AppServices.connectivity,
                builder:
                    (ctx, _) => AppServices.connectivity.isOffline
                        ? const OfflineBanner()
                        : const SizedBox.shrink(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GlassBtn extends StatelessWidget {
  const _GlassBtn({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _StatsPanel extends StatelessWidget {
  const _StatsPanel({
    required this.event,
    required this.scanning,
    required this.onCodeEntry,
  });

  final Event event;
  final bool scanning;
  final VoidCallback onCodeEntry;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
        boxShadow: ZShadows.card,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.todayChecked.toUpperCase(),
                      style: ZText.labelSm(
                        color: Colors.white.withOpacity(0.55),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${event.scannedToday}',
                          style: ZText.numeric(color: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '/ ${_fmt(event.capacity)}',
                          style: ZText.subSemibold(color: ZColors.yellowLt),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _StatChip(
                    value: '${event.validToday}',
                    label: 'VALID',
                    color: ZColors.green,
                  ),
                  const SizedBox(width: 8),
                  _StatChip(
                    value: '${event.usedToday}',
                    label: 'USED',
                    color: ZColors.amber,
                  ),
                  const SizedBox(width: 8),
                  _StatChip(
                    value: '${event.invalidToday}',
                    label: 'FAIL',
                    color: ZColors.red,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: Colors.white.withOpacity(0.08), height: 1),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ScanAction(
                icon: Icons.photo_library_outlined,
                label: S.scanFromGallery,
                disabled: scanning,
                onTap: onCodeEntry,
              ),
              Container(
                width: 1,
                height: 16,
                color: Colors.white.withOpacity(0.16),
              ),
              _ScanAction(
                icon: Icons.keyboard_outlined,
                label: scanning ? 'Scanning...' : S.enterCode,
                disabled: scanning,
                onTap: onCodeEntry,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(1).replaceAll('.0', '')}k';
    }
    return n.toString();
  }
}

class _ScanAction extends StatelessWidget {
  const _ScanAction({
    required this.icon,
    required this.label,
    required this.disabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled ? 0.55 : 1,
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(label, style: ZText.bodyMedium(color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(value, style: ZText.numeric(color: color, size: 16)),
          Text(label, style: ZText.labelSm(color: color)),
        ],
      ),
    );
  }
}

class _WebScannerFallback extends StatefulWidget {
  const _WebScannerFallback({
    required this.event,
    required this.onScan,
    required this.onBack,
  });

  final Event event;
  final Future<void> Function(String) onScan;
  final VoidCallback onBack;

  @override
  State<_WebScannerFallback> createState() => _WebScannerFallbackState();
}

class _WebScannerFallbackState extends State<_WebScannerFallback> {
  final _tc = TextEditingController();
  bool _scanning = false;

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _tc.text.trim();
    if (code.isEmpty) return;
    setState(() => _scanning = true);
    await widget.onScan(code);
    if (mounted) {
      _tc.clear();
      setState(() => _scanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZColors.scannerBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${widget.event.name} - ${widget.event.venue}',
                      style: ZText.subSemibold(color: Colors.white),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 48),
              Center(
                child: Icon(
                  Icons.qr_code_scanner,
                  color: Colors.white.withOpacity(0.3),
                  size: 120,
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Web дээр камер ажиллахгүй',
                  style: ZText.title(color: Colors.white.withOpacity(0.5)),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Тасалбарын кодыг гараар оруулна уу',
                  style: ZText.sub(color: Colors.white.withOpacity(0.35)),
                ),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _tc,
                autofocus: true,
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  letterSpacing: 2,
                ),
                decoration: InputDecoration(
                  hintText: 'ZCL-A4-0012',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.08),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.12),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.12),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: ZColors.purple),
                  ),
                ),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _scanning ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: ZColors.purple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child:
                      _scanning
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                          : Text(
                            S.enterCode,
                            style: ZText.bodyMedium(color: Colors.white),
                          ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
