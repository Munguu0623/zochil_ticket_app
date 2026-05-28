import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/widgets/z_pill.dart';
import '../../../core/widgets/zochil_logo.dart';
import '../../../core/constants/app_strings.dart';
import '../models/event.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  List<Event> _events = const [];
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
      final events = await AppServices.eventsRepository.listEvents();
      if (mounted) {
        setState(() {
          _events = events;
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
    return Scaffold(
      backgroundColor: ZColors.bg,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _Header(eventCount: _events.length)),
          if (_loading)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: ZColors.purple),
              ),
            )
          else if (_error != null)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Холбогдоход алдаа гарлаа',
                      style: ZText.body(color: ZColors.mute),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: _load,
                      child: Text(
                        S.retryBtn,
                        style: ZText.bodySemibold(color: ZColors.purple),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
              sliver: SliverList.separated(
                itemCount: _events.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) =>
                    _EventCard(event: _events[i], active: i == 0),
              ),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.eventCount});
  final int eventCount;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateLabel = 'ӨНӨӨДӨР · ${now.day}/${now.month}';
    final userName = AppServices.auth.profile?.name ?? '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 70, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: ZColors.purple,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(child: ZochilMark(size: 22)),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Сайн байна уу,', style: ZText.caption()),
                  Text(userName, style: ZText.bodySemibold()),
                ],
              ),
              const Spacer(),
              Stack(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: ZColors.line),
                    ),
                    child: const Icon(
                      Icons.notifications_outlined,
                      color: ZColors.ink,
                      size: 18,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: ZColors.pink,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text(S.eventsTitle, style: ZText.h2()),
          const SizedBox(height: 18),
          // Search bar (static UI — search not yet wired)
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ZColors.line),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                const Icon(Icons.search, color: ZColors.mute, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    S.searchHint,
                    style: ZText.body(color: ZColors.muteLt),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: ZColors.bg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('⌘ K', style: ZText.labelSm()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(dateLabel, style: ZText.label()),
              Text(
                'Бүгд ($eventCount)',
                style: ZText.subSemibold(color: ZColors.purple),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event, required this.active});
  final Event event;
  final bool active;

  Color get _accent => switch (event.tone) {
    EventTone.purple => ZColors.purple,
    EventTone.pink => ZColors.pink,
    EventTone.yellow => ZColors.yellow,
  };

  ZPillTone get _pillTone => switch (event.tone) {
    EventTone.purple => ZPillTone.purple,
    EventTone.pink => ZPillTone.pink,
    EventTone.yellow => ZPillTone.amber,
  };

  String get _tagLabel => switch (event.tag) {
    EventTag.active => S.tagActive,
    EventTag.soon => S.tagSoon,
    EventTag.almostFull => S.tagAlmost,
  };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/scanner', extra: event),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: active ? ZColors.purple : ZColors.line,
            width: active ? 2 : 1,
          ),
          boxShadow: active
              ? ZShadows.cardActive(ZColors.purple)
              : ZShadows.card,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            children: [
              // Accent left stripe
              Positioned(
                top: 0,
                left: 0,
                bottom: 0,
                child: Container(width: 4, color: _accent),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ZPill(label: _tagLabel, tone: _pillTone),
                              const SizedBox(height: 10),
                              Text(event.name, style: ZText.title()),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today_outlined,
                                    color: ZColors.mute,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${event.venue} · ${event.time}',
                                    style: ZText.sub(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (active) ...[
                          const SizedBox(width: 12),
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: ZColors.purple,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: event.fillRatio,
                              minHeight: 6,
                              backgroundColor: ZColors.bg,
                              color: _accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${_fmt(event.soldCount)}/${_fmt(event.capacity)}',
                          style: ZText.labelSm(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
