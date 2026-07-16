import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/motion/echo_motion.dart';
import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_radii.dart';
import '../../../../core/theme/echo_shadows.dart';
import '../../../../core/theme/echo_spacing.dart';
import '../../../../core/theme/echo_typography.dart';
import '../../../../core/widgets/echo_media_image.dart';
import '../../domain/entities/wrapped_stats_entity.dart';
import '../../domain/repositories/wrapped_repository.dart';
import '../bloc/wrapped_bloc.dart';

class WrappedPage extends StatefulWidget {
  const WrappedPage({super.key, this.initialPeriod = WrappedPeriod.monthly});

  final WrappedPeriod initialPeriod;

  @override
  State<WrappedPage> createState() => _WrappedPageState();
}

class _WrappedPageState extends State<WrappedPage> {
  late WrappedPeriod _period = widget.initialPeriod;
  final _pageController = PageController();
  int _page = 0;

  @override
  void initState() {
    super.initState();
    context.read<WrappedBloc>().add(WrappedLoadRequested(period: _period));
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _reload(WrappedPeriod period) {
    setState(() {
      _period = period;
      _page = 0;
    });
    _pageController.jumpToPage(0);
    context.read<WrappedBloc>().add(WrappedLoadRequested(period: period));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EchoColors.heroDeep,
      body: SafeArea(
        child: BlocBuilder<WrappedBloc, WrappedState>(
          builder: (context, state) {
            return Column(
              children: [
                _buildHeader(),
                _buildPeriodToggle(),
                Expanded(child: _buildBody(state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, 8, EchoSpacing.screenH, 0),
      child: Row(
        children: [
          EchoPressable(
            onTap: () => context.pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: EchoColors.canvas.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.x, color: EchoColors.canvas, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          Text('Echo Wrapped', style: EchoTypography.title(color: EchoColors.canvas)),
        ],
      ),
    );
  }

  Widget _buildPeriodToggle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, 16, EchoSpacing.screenH, 8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: EchoColors.canvas.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(EchoRadii.pill),
        ),
        child: Row(
          children: [
            _periodChip('Monthly', WrappedPeriod.monthly),
            _periodChip('Weekly', WrappedPeriod.weekly),
          ],
        ),
      ),
    );
  }

  Widget _periodChip(String label, WrappedPeriod period) {
    final selected = _period == period;
    return Expanded(
      child: EchoPressable(
        onTap: () {
          if (selected) return;
          EchoMotion.tap();
          _reload(period);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? EchoColors.hero : Colors.transparent,
            borderRadius: BorderRadius.circular(EchoRadii.pill),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: EchoTypography.body(color: EchoColors.canvas).copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(WrappedState state) {
    if (state is WrappedLoading) {
      return const Center(child: CircularProgressIndicator(color: EchoColors.lime));
    }
    if (state is WrappedFailure) {
      return _messageCard('Could not load recap', state.message);
    }
    if (state is WrappedEmpty) {
      return _messageCard(
        'Not enough moments yet',
        _period == WrappedPeriod.weekly
            ? 'Post a few times this week and your recap will appear here.'
            : 'Capture moments this month to unlock your Wrapped.',
      );
    }
    if (state is WrappedLoaded) {
      return _buildCards(state.stats);
    }
    return const SizedBox.shrink();
  }

  Widget _messageCard(String title, String body) {
    return Padding(
      padding: const EdgeInsets.all(EchoSpacing.screenH),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: EchoColors.canvas.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(EchoRadii.hero),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: EchoTypography.title(color: EchoColors.canvas), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(body, style: EchoTypography.body(color: EchoColors.canvas.withValues(alpha: 0.7)), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCards(WrappedStatsEntity stats) {
    final cards = _cardsFor(stats);
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: cards.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, index) => Padding(
              padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, 8, EchoSpacing.screenH, 0),
              child: cards[index].animate().fadeIn(duration: 280.ms).scale(begin: const Offset(0.96, 0.96)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(cards.length, (i) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: i == _page ? 20 : 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: i == _page ? EchoColors.lime : EchoColors.canvas.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  List<Widget> _cardsFor(WrappedStatsEntity stats) {
    final hourLabel = stats.mostActiveHour != null ? _formatHour(stats.mostActiveHour!) : null;
    final cards = <Widget>[
      _WrappedCard(
        gradient: [EchoColors.hero, EchoColors.pink.withValues(alpha: 0.85)],
        title: stats.periodLabel,
        subtitle: stats.subtitle,
        icon: LucideIcons.sparkles,
      ),
      _WrappedCard(
        gradient: [EchoColors.heroDark, EchoColors.hero],
        title: '${stats.totalMoments}',
        subtitle: 'moments captured',
        detail: '${stats.photoCount} photos · ${stats.videoCount} videos · ${stats.voiceCount} voice',
        icon: LucideIcons.camera,
      ),
    ];

    if (stats.topLocation != null) {
      cards.add(_WrappedCard(
        gradient: [const Color(0xFF0F766E), EchoColors.mint],
        title: stats.topLocation!,
        subtitle: 'your top place',
        detail: '${stats.topLocationCount} moments here',
        icon: LucideIcons.mapPin,
      ));
    }

    if (stats.mostActiveWeekday != null) {
      cards.add(_WrappedCard(
        gradient: [EchoColors.pink, EchoColors.hero],
        title: stats.mostActiveWeekday!,
        subtitle: 'most active day',
        detail: hourLabel != null ? 'Usually around $hourLabel' : null,
        icon: LucideIcons.calendar,
      ));
    }

    if (stats.longestStreakDays > 1) {
      cards.add(_WrappedCard(
        gradient: [EchoColors.hero, EchoColors.lime.withValues(alpha: 0.7)],
        title: '${stats.longestStreakDays} days',
        subtitle: 'longest posting streak',
        icon: LucideIcons.flame,
      ));
    }

    if (stats.topMood != null) {
      cards.add(_WrappedCard(
        gradient: [const Color(0xFF7C3AED), EchoColors.pink],
        title: stats.topMood!,
        subtitle: 'your most-used mood',
        icon: LucideIcons.heart,
      ));
    }

    if (stats.happiestDay != null) {
      cards.add(_WrappedCard(
        gradient: [EchoColors.yellow, EchoColors.pink],
        title: DateFormat('EEEE, MMM d').format(stats.happiestDay!),
        subtitle: 'happiest day',
        detail: '${stats.happiestDayCount} moments',
        icon: LucideIcons.sun,
      ));
    }

    if (stats.totalReactions > 0) {
      cards.add(_WrappedCard(
        gradient: [EchoColors.pink, EchoColors.heroDark],
        title: '${stats.totalReactions}',
        subtitle: 'reactions from friends',
        icon: LucideIcons.messageCircleHeart,
      ));
    }

    if (stats.distanceKm != null) {
      cards.add(_WrappedCard(
        gradient: [EchoColors.blue, EchoColors.hero],
        title: '${stats.distanceKm} km',
        subtitle: 'distance between moments',
        icon: LucideIcons.route,
      ));
    }

    if (stats.highlights.isNotEmpty) {
      cards.add(_HighlightsCard(highlights: stats.highlights));
    }

    if (stats.albumSuggestions.isNotEmpty) {
      cards.add(_AlbumsCard(suggestions: stats.albumSuggestions));
    }

    cards.add(_WrappedCard(
      gradient: [EchoColors.heroDeep, EchoColors.hero],
      title: 'Keep going',
      subtitle: 'Your story is still being written.',
      icon: LucideIcons.arrowRight,
    ));

    return cards;
  }

  String _formatHour(int hour) {
    final time = DateTime(2000, 1, 1, hour);
    return DateFormat('h a').format(time).toLowerCase();
  }
}

class _WrappedCard extends StatelessWidget {
  const _WrappedCard({
    required this.gradient,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.detail,
  });

  final List<Color> gradient;
  final String title;
  final String subtitle;
  final String? detail;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(EchoRadii.hero),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: gradient),
        boxShadow: EchoShadows.float,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: EchoColors.canvas.withValues(alpha: 0.9), size: 28),
          const Spacer(),
          Text(
            title,
            style: EchoTypography.display(color: EchoColors.canvas).copyWith(fontSize: 36, height: 1.05),
          ),
          const SizedBox(height: 8),
          Text(subtitle, style: EchoTypography.body(color: EchoColors.canvas.withValues(alpha: 0.85)).copyWith(fontSize: 18)),
          if (detail != null) ...[
            const SizedBox(height: 8),
            Text(detail!, style: EchoTypography.caption(color: EchoColors.canvas.withValues(alpha: 0.7))),
          ],
        ],
      ),
    );
  }
}

class _HighlightsCard extends StatelessWidget {
  const _HighlightsCard({required this.highlights});

  final List<WrappedHighlightEntity> highlights;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(EchoRadii.hero),
        color: EchoColors.canvas.withValues(alpha: 0.08),
        border: Border.all(color: EchoColors.canvas.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Top moments', style: EchoTypography.title(color: EchoColors.canvas)),
          const SizedBox(height: 4),
          Text('Ranked by reactions', style: EchoTypography.caption(color: EchoColors.canvas.withValues(alpha: 0.6))),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.separated(
              itemCount: highlights.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final h = highlights[i];
                return Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: h.mediaUrl != null
                          ? EchoMediaImage(h.mediaUrl!, width: 52, height: 52, fit: BoxFit.cover)
                          : Container(
                              width: 52,
                              height: 52,
                              color: EchoColors.hero.withValues(alpha: 0.5),
                              child: Icon(
                                h.caption.length > 20 ? LucideIcons.mic : LucideIcons.image,
                                color: EchoColors.canvas,
                              ),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            h.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EchoTypography.body(color: EchoColors.canvas),
                          ),
                          Text(
                            DateFormat('MMM d · h:mm a').format(h.createdAt),
                            style: EchoTypography.caption(color: EchoColors.canvas.withValues(alpha: 0.55)),
                          ),
                        ],
                      ),
                    ),
                    if (h.reactionCount > 0)
                      Text('${h.reactionCount} ❤️', style: EchoTypography.caption(color: EchoColors.lime)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AlbumsCard extends StatelessWidget {
  const _AlbumsCard({required this.suggestions});

  final List<WrappedAlbumSuggestionEntity> suggestions;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(EchoRadii.hero),
        gradient: LinearGradient(
          colors: [EchoColors.mint.withValues(alpha: 0.35), EchoColors.hero.withValues(alpha: 0.9)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(LucideIcons.bookOpen, color: EchoColors.canvas, size: 28),
          const SizedBox(height: 16),
          Text('Suggested chapters', style: EchoTypography.title(color: EchoColors.canvas)),
          const SizedBox(height: 4),
          Text('Auto-grouped from your moments', style: EchoTypography.caption(color: EchoColors.canvas.withValues(alpha: 0.7))),
          const Spacer(),
          ...suggestions.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(s.title, style: EchoTypography.body(color: EchoColors.canvas).copyWith(fontWeight: FontWeight.w600)),
                  ),
                  Text('${s.momentCount} moments', style: EchoTypography.caption(color: EchoColors.canvas.withValues(alpha: 0.7))),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
