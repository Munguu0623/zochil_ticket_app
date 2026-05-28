import 'package:flutter/material.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_strings.dart';
import '../models/scan_entry.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<ScanEntry> _remoteEntries = const [];
  ScanStatus? _filter;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final entries = await AppServices.historyRepository.listRemoteHistory();
      if (mounted) {
        setState(() {
          _remoteEntries = entries;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ScanEntry>>(
      stream: AppServices.historyRepository.watchPendingScans(),
      builder: (context, snapshot) {
        final pendingEntries = snapshot.data ?? const <ScanEntry>[];
        final entries = [...pendingEntries, ..._remoteEntries]
          ..sort((a, b) => b.scannedAt.compareTo(a.scannedAt));

        final total = entries.length;
        final valid = entries.where((e) => e.status == ScanStatus.valid).length;
        final used = entries.where((e) => e.status == ScanStatus.used).length;
        final invalid = entries
            .where((e) => e.status == ScanStatus.invalid)
            .length;
        final pending = entries
            .where((e) => e.status == ScanStatus.pending)
            .length;

        final filtered = _filter == null
            ? entries
            : entries.where((e) => e.status == _filter).toList();

        return Scaffold(
          backgroundColor: ZColors.bg,
          body: Column(
            children: [
              _PurpleHeader(
                total: total,
                valid: valid,
                used: used,
                invalid: invalid,
                pending: pending,
              ),
              _FilterChips(
                active: _filter,
                total: total,
                valid: valid,
                used: used,
                invalid: invalid,
                pending: pending,
                onSelect: (f) => setState(() => _filter = f),
              ),
              Expanded(
                child: _loading && entries.isEmpty
                    ? const Center(
                        child: CircularProgressIndicator(color: ZColors.purple),
                      )
                    : _error != null && entries.isEmpty
                    ? _HistoryError(onRetry: _load)
                    : filtered.isEmpty
                    ? Center(
                        child: Text(
                          'Scan байхгүй',
                          style: ZText.sub(color: ZColors.ink.withOpacity(0.4)),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        itemCount: filtered.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          if (i == 0) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 4,
                              ),
                              child: Text('ЯГ ОДОО', style: ZText.labelSm()),
                            );
                          }
                          return _ScanRow(entry: filtered[i - 1]);
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HistoryError extends StatelessWidget {
  const _HistoryError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Холбогдоход алдаа гарлаа',
            style: ZText.body(color: ZColors.mute),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: onRetry,
            child: Text(
              S.retryBtn,
              style: ZText.bodySemibold(color: ZColors.purple),
            ),
          ),
        ],
      ),
    );
  }
}

class _PurpleHeader extends StatelessWidget {
  const _PurpleHeader({
    required this.total,
    required this.valid,
    required this.used,
    required this.invalid,
    required this.pending,
  });

  final int total, valid, used, invalid, pending;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 16,
        20,
        28,
      ),
      decoration: const BoxDecoration(
        color: ZColors.purple,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const Spacer(),
              if (pending > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 10,
                        height: 10,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$pending pending',
                        style: ZText.labelSm(color: Colors.orange),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(S.historyTitle, style: ZText.h2(color: Colors.white)),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final m in [
                ('$total', 'НИЙТ', Colors.white),
                ('$valid', 'VALID', ZColors.yellow),
                ('$used', 'USED', ZColors.yellowLt),
                ('$invalid', 'FAIL', ZColors.pinkLt),
              ])
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.$1, style: ZText.numeric(color: m.$3, size: 20)),
                        Text(
                          m.$2,
                          style: ZText.labelSm(
                            color: Colors.white.withOpacity(0.65),
                          ),
                        ),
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

class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.active,
    required this.onSelect,
    required this.total,
    required this.valid,
    required this.used,
    required this.invalid,
    required this.pending,
  });

  final ScanStatus? active;
  final ValueChanged<ScanStatus?> onSelect;
  final int total, valid, used, invalid, pending;

  @override
  Widget build(BuildContext context) {
    final chips = [
      (null, '$total ${S.filterAll}'),
      (ScanStatus.valid, S.filterValid),
      (ScanStatus.used, S.filterUsed),
      (ScanStatus.invalid, S.filterInvalid),
      (ScanStatus.pending, 'Pending $pending'),
    ];
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        children: chips.map((c) {
          final selected = active == c.$1;
          return GestureDetector(
            onTap: () => onSelect(c.$1),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? ZColors.ink : Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: selected ? null : Border.all(color: ZColors.line),
              ),
              child: Text(
                c.$2,
                style: ZText.subSemibold(
                  color: selected ? Colors.white : ZColors.ink,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ScanRow extends StatelessWidget {
  const _ScanRow({required this.entry});
  final ScanEntry entry;

  @override
  Widget build(BuildContext context) {
    final (bgColor, fgColor, icon) = switch (entry.status) {
      ScanStatus.valid => (
        ZColors.green.withOpacity(0.10),
        ZColors.greenDk,
        const Icon(Icons.check, color: ZColors.greenDk, size: 14),
      ),
      ScanStatus.used => (
        ZColors.amber.withOpacity(0.14),
        const Color(0xFFA86200),
        const Icon(Icons.access_time, color: Color(0xFFA86200), size: 14),
      ),
      ScanStatus.invalid => (
        ZColors.red.withOpacity(0.10),
        ZColors.redDk,
        const Icon(Icons.close, color: ZColors.redDk, size: 12),
      ),
      ScanStatus.pending => (
        Colors.blue.withOpacity(0.08),
        Colors.blue,
        const SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(
            strokeWidth: 1.5,
            color: Colors.blue,
          ),
        ),
      ),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ZColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(child: icon),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        entry.holderName,
                        style: ZText.subSemibold(
                          color: ZColors.ink,
                        ).copyWith(fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(entry.time, style: ZText.caption()),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  entry.status == ScanStatus.pending
                      ? '${entry.code} · sync хүлээж байна…'
                      : '${entry.code} · ${entry.seat}',
                  style: ZText.code(),
                ),
                // Show "Already used by..." detail after sync
                if (entry.status == ScanStatus.used &&
                    entry.firstScannedBy != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      'First scanned by ${entry.firstScannedBy}'
                      '${entry.firstScannedAt != null ? " · ${_fmtIso(entry.firstScannedAt!)}" : ""}',
                      style: ZText.caption().copyWith(
                        color: const Color(0xFFA86200),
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

  String _fmtIso(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso;
    }
  }
}
