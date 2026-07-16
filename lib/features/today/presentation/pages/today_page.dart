import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/config/app_assets.dart';
import '../../../../core/motion/echo_motion.dart';
import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_radii.dart';
import '../../../../core/theme/echo_shadows.dart';
import '../../../../core/theme/echo_spacing.dart';
import '../../../../core/theme/echo_typography.dart';
import '../../../../core/widgets/brand_widgets.dart';
import '../../../../core/widgets/echo_brand_name.dart';
import '../../../../core/widgets/echo_card.dart';
import '../../../../core/widgets/echo_media_image.dart';
import '../../../../core/widgets/echo_skeleton.dart';
import '../../../../core/widgets/echo_text.dart';
import '../../../feed/domain/entities/post_entity.dart';
import '../../../feed/presentation/bloc/feed_bloc.dart';
import '../../../feed/presentation/bloc/profile_bloc.dart';
import '../../../stories/domain/entities/story_entity.dart';
import '../../../stories/presentation/bloc/story_bloc.dart';
import '../widgets/daily_journal_card.dart';
import '../widgets/feed_post_tile.dart';
import '../widgets/reel_post_view.dart';
import '../widgets/today_greeting.dart';
import '../../domain/usecases/compute_daily_journal.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({super.key});

  @override
  State<TodayPage> createState() => _TodayPageState();
}

enum _FeedTab { you, friends }

class _TodayPageState extends State<TodayPage> {
  _FeedTab _feedTab = _FeedTab.you;
  bool _showReelsFeed = false;
  bool _isRefreshing = false;
  final PageController _pageController = PageController();
  static const _dailyJournal = ComputeDailyJournalUseCase();

  Future<void> _refreshHome() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    EchoMotion.tap();

    context.read<FeedBloc>().add(const FeedArchiveExpiredRequested());
    context.read<StoryBloc>().add(const StoryLoadRequested());
    context.read<ProfileBloc>().add(const ProfileLoadRequested());

    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _isRefreshing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Feed refreshed'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    final feed = context.read<FeedBloc>();
    feed.add(const FeedArchiveExpiredRequested());
    feed.add(const FeedLoadRequested());
    context.read<StoryBloc>().add(const StoryLoadRequested());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EchoColors.soft,
      body: BlocBuilder<FeedBloc, FeedState>(
        builder: (context, feedState) {
          final (myPosts, friendsPosts) = switch (feedState) {
            FeedLoaded(:final myPosts, :final friendsPosts) => (myPosts, friendsPosts),
            FeedEmpty() => (<PostEntity>[], <PostEntity>[]),
            _ => (<PostEntity>[], <PostEntity>[]),
          };
          final posts = _feedTab == _FeedTab.you ? myPosts : friendsPosts;
          final totalPosts = myPosts.length + friendsPosts.length;

          if (_showReelsFeed && posts.isNotEmpty) {
            return _ReelsFeedView(
              posts: posts,
              isFriendsFeed: _feedTab == _FeedTab.friends,
              onClose: () => setState(() => _showReelsFeed = false),
              pageController: _pageController,
              myCount: myPosts.length,
              friendsCount: friendsPosts.length,
              currentTab: _feedTab,
              onTabChanged: (tab) => setState(() {
                _feedTab = tab;
                _pageController.jumpToPage(0);
              }),
            );
          }

          return Stack(
            fit: StackFit.expand,
            children: [
              const _TodayBackdrop(),
              SafeArea(
                child:
                 AnimationLimiter(
                  child: CustomScrollView(
                    slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, EchoSpacing.sm, EchoSpacing.screenH, 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            EchoBrandName(size: BrandNameSize.compact).animate().fadeIn().slideX(begin: -0.08, end: 0, curve: EchoMotion.spring),
                            _TodayRefreshButton(
                              isRefreshing: _isRefreshing,
                              onRefresh: _refreshHome,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, EchoSpacing.md, EchoSpacing.screenH, 0),
                        child: BlocBuilder<ProfileBloc, ProfileState>(
                          builder: (context, state) {
                            if (state is ProfileLoading) {
                              return const EchoHeroSkeleton();
                            }
                            final displayName = switch (state) {
                              ProfileLoaded(:final profile) => profile.displayName.trim().isNotEmpty
                                  ? profile.displayName.trim()
                                  : 'there',
                              _ => 'there',
                            };
                            return _TodayHeroCard(displayName: displayName, postCount: totalPosts)
                                .animate()
                                .fadeIn(delay: 60.ms)
                                .slideY(begin: 0.08, end: 0, curve: EchoMotion.spring);
                          },
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, EchoSpacing.md, EchoSpacing.screenH, 0),
                        child: DailyJournalCard(journal: _dailyJournal(myPosts))
                            .animate()
                            .fadeIn(delay: 90.ms)
                            .slideY(begin: 0.06, end: 0, curve: EchoMotion.spring),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, EchoSpacing.lg, EchoSpacing.screenH, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const EchoText('Stories', variant: EchoTextVariant.caption, color: EchoColors.mute),
                            const SizedBox(height: EchoSpacing.sm),
                            BlocBuilder<StoryBloc, StoryState>(
                              builder: (context, storyState) {
                                if (storyState is StoryLoading) {
                                  return const EchoStoriesSkeleton();
                                }

                                final highlight = storyState is StoryLoaded && storyState.highlightOwnStories;
                                final ownCount = storyState is StoryLoaded ? storyState.ownStoryCount : 0;

                                return BlocBuilder<ProfileBloc, ProfileState>(
                                  builder: (context, profileState) {
                                    final (storyName, avatarUrl) = switch (profileState) {
                                      ProfileLoaded(:final profile) => (
                                        profile.displayName.trim().isNotEmpty ? profile.displayName.trim() : 'Me',
                                        profile.avatarUrl,
                                      ),
                                      _ => ('Me', null as String?),
                                    };

                                    StoryGroupEntity? ownGroup;
                                    if (storyState is StoryLoaded) {
                                      ownGroup = storyState.ownGroup;
                                    }

                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        if (highlight && ownCount > 0)
                                          Padding(
                                            padding: const EdgeInsets.only(bottom: EchoSpacing.sm),
                                            child: Container(
                                              width: double.infinity,
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: EchoSpacing.md,
                                                vertical: EchoSpacing.sm,
                                              ),
                                              decoration: BoxDecoration(
                                                color: EchoColors.lime.withValues(alpha: 0.35),
                                                borderRadius: BorderRadius.circular(EchoRadii.lg),
                                                border: Border.all(color: EchoColors.lime.withValues(alpha: 0.6)),
                                              ),
                                              child: Row(
                                                children: [
                                                  const Icon(LucideIcons.circle, size: 16, color: EchoColors.ink),
                                                  const SizedBox(width: EchoSpacing.xs),
                                                  Expanded(
                                                    child: Text(
                                                      ownCount == 1
                                                          ? 'Story live! Tap your ring to watch.'
                                                          : '$ownCount stories live — tap your ring to watch.',
                                                      style: EchoTypography.caption(color: EchoColors.ink),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ).animate().fadeIn().slideY(begin: -0.1, end: 0),
                                          ),
                                        Row(
                                          children: [
                                            if (ownGroup != null && ownGroup.hasActiveStories)
                                              _StoryRing(
                                                name: storyName,
                                                avatarUrl: avatarUrl,
                                                hasStory: true,
                                                highlight: highlight,
                                                storyCount: ownCount,
                                                index: 0,
                                                onTap: () {
                                                  context.read<StoryBloc>().add(const StoryHighlightDismissed());
                                                  context.push('/story-viewer', extra: ownGroup);
                                                },
                                              )
                                            else
                                              _StoryRing(
                                                name: storyName,
                                                avatarUrl: avatarUrl,
                                                hasStory: false,
                                                index: 0,
                                                onTap: () => context.go('/capture'),
                                              ),
                                            const SizedBox(width: EchoSpacing.sm),
                                            EchoPressable(
                                              onTap: () => context.go('/capture'),
                                              child: Container(
                                                width: 68,
                                                height: 68,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: Border.all(color: EchoColors.hero.withValues(alpha: 0.25), width: 2),
                                                  color: EchoColors.canvas.withValues(alpha: 0.7),
                                                ),
                                                child: const Icon(LucideIcons.plus, color: EchoColors.hero, size: 22),
                                              ),
                                            ),
                                            if (storyState is StoryLoaded)
                                              ...storyState.groups.where((g) => !g.isOwn).map(
                                                (group) => Padding(
                                                  padding: const EdgeInsets.only(left: EchoSpacing.sm),
                                                  child: _StoryRing(
                                                    name: group.authorName,
                                                    avatarUrl: group.avatarUrl,
                                                    hasStory: true,
                                                    index: 1,
                                                    onTap: () => context.push('/story-viewer', extra: group),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ).animate().fadeIn(delay: 120.ms),
                      ),
                    ),
                    if (feedState is FeedLoading) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, EchoSpacing.lg, EchoSpacing.screenH, EchoSpacing.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              EchoText(
                                _feedTab == _FeedTab.you ? 'Mine' : 'Friend feed',
                                variant: EchoTextVariant.caption,
                                color: EchoColors.mute,
                              ),
                              const SizedBox(height: EchoSpacing.sm),
                              _FeedTabPicker(
                                tab: _feedTab,
                                myCount: myPosts.length,
                                friendsCount: friendsPosts.length,
                                onChanged: (tab) => setState(() => _feedTab = tab),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.only(top: EchoSpacing.sm, bottom: 120),
                          child: EchoFeedGridSkeleton(),
                        ),
                      ),
                    ] else if (feedState is FeedFailure)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(EchoSpacing.screenH),
                          child: EchoCard(tone: EchoTone.pink, child: EchoText(feedState.message, variant: EchoTextVariant.body)),
                        ),
                      )
                    else ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, EchoSpacing.lg, EchoSpacing.screenH, EchoSpacing.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              EchoText(
                                _feedTab == _FeedTab.you ? 'Mine' : 'Friend feed',
                                variant: EchoTextVariant.caption,
                                color: EchoColors.mute,
                              ),
                              const SizedBox(height: EchoSpacing.sm),
                              _FeedTabPicker(
                                tab: _feedTab,
                                myCount: myPosts.length,
                                friendsCount: friendsPosts.length,
                                onChanged: (tab) => setState(() => _feedTab = tab),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (posts.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(EchoSpacing.screenH),
                            child: _feedTab == _FeedTab.friends
                                ? _FriendsFeedEmpty(onConnect: () => context.push('/connect'))
                                : _TodayEmptyState(onCapture: () => context.go('/capture')),
                          ).animate().fadeIn(delay: 180.ms).slideY(begin: 0.06, end: 0, curve: EchoMotion.spring),
                        )
                      else
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, EchoSpacing.sm, EchoSpacing.screenH, 16),
                            child: _WatchMomentsCard(
                              posts: posts,
                              onTap: () {
                                setState(() => _showReelsFeed = true);
                                EchoMotion.tap();
                              },
                            ).animate().fadeIn(delay: 180.ms).slideY(begin: 0.06, end: 0, curve: EchoMotion.spring),
                          ),
                        ),
                    ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReelsFeedView extends StatelessWidget {
  const _ReelsFeedView({
    required this.posts,
    required this.isFriendsFeed,
    required this.onClose,
    required this.pageController,
    required this.myCount,
    required this.friendsCount,
    required this.currentTab,
    required this.onTabChanged,
  });

  final List<PostEntity> posts;
  final bool isFriendsFeed;
  final VoidCallback onClose;
  final PageController pageController;
  final int myCount;
  final int friendsCount;
  final _FeedTab currentTab;
  final ValueChanged<_FeedTab> onTabChanged;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PageView.builder(
          controller: pageController,
          scrollDirection: Axis.vertical,
          itemCount: posts.length,
          itemBuilder: (context, index) {
            return ReelPostView(
              post: posts[index],
              isFriendsFeed: isFriendsFeed,
            );
          },
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                EchoPressable(
                  onTap: () {
                    EchoMotion.tap();
                    onClose();
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: EchoColors.ink.withValues(alpha: 0.72),
                      shape: BoxShape.circle,
                      border: Border.all(color: EchoColors.canvas.withValues(alpha: 0.25)),
                    ),
                    child: const Icon(LucideIcons.x, color: EchoColors.canvas, size: 20),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ReelsFeedTabPicker(
                    tab: currentTab,
                    myCount: myCount,
                    friendsCount: friendsCount,
                    onChanged: onTabChanged,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ReelsFeedTabPicker extends StatelessWidget {
  const _ReelsFeedTabPicker({
    required this.tab,
    required this.myCount,
    required this.friendsCount,
    required this.onChanged,
  });

  final _FeedTab tab;
  final int myCount;
  final int friendsCount;
  final ValueChanged<_FeedTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: EchoColors.ink.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(EchoRadii.pill),
        border: Border.all(
          color: EchoColors.canvas.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ReelsTabChip(
              label: 'Mine',
              count: myCount,
              selected: tab == _FeedTab.you,
              onTap: () => onChanged(_FeedTab.you),
            ),
          ),
          Expanded(
            child: _ReelsTabChip(
              label: 'Friends',
              count: friendsCount,
              selected: tab == _FeedTab.friends,
              onTap: () => onChanged(_FeedTab.friends),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReelsTabChip extends StatelessWidget {
  const _ReelsTabChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EchoPressable(
      onTap: () {
        EchoMotion.tap();
        onTap();
      },
      child: AnimatedContainer(
        duration: EchoMotion.fast,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? EchoColors.canvas.withValues(alpha: 0.95)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(EchoRadii.pill),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EchoTypography.button(
                  color: selected ? EchoColors.ink : EchoColors.canvas,
                ).copyWith(fontSize: 12),
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: selected
                      ? EchoColors.hero.withValues(alpha: 0.15)
                      : EchoColors.canvas.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(EchoRadii.pill),
                ),
                child: Text(
                  '$count',
                  style: EchoTypography.caption(
                    color: selected ? EchoColors.ink : EchoColors.canvas,
                  ).copyWith(fontSize: 10, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TodayBackdrop extends StatelessWidget {
  const _TodayBackdrop();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                EchoColors.heroLight.withValues(alpha: 0.14),
                EchoColors.soft,
                EchoColors.canvas,
              ],
              stops: const [0.0, 0.35, 1.0],
            ),
          ),
        ),
        Positioned(
          top: -40,
          right: -20,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(shape: BoxShape.circle, color: EchoColors.yellow.withValues(alpha: 0.35)),
          ),
        ),
        Positioned(
          top: 120,
          left: -60,
          child: Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(shape: BoxShape.circle, color: EchoColors.pink.withValues(alpha: 0.25)),
          ),
        ),
        Positioned(
          bottom: 200,
          right: 20,
          child: Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(shape: BoxShape.circle, color: EchoColors.mint.withValues(alpha: 0.35)),
          ),
        ),
      ],
    );
  }
}

class _WatchMomentsCard extends StatelessWidget {
  const _WatchMomentsCard({
    required this.posts,
    required this.onTap,
  });

  final List<PostEntity> posts;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final count = posts.length;
    final lead = posts.first;
    final hoursLeft = lead.expiresAt.difference(DateTime.now().toUtc()).inHours.clamp(0, 24);
    final hasMedia = lead.mediaUrl != null && lead.type != 'voice';

    return EchoPressable(
      onTap: onTap,
      scale: 0.98,
      child: Container(
        height: 132,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(EchoRadii.hero),
          color: EchoColors.heroDeep,
          boxShadow: EchoShadows.float,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -30,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: EchoColors.pink.withValues(alpha: 0.22),
                ),
              ),
            ),
            Positioned(
              left: -10,
              bottom: -24,
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: EchoColors.lime.withValues(alpha: 0.15),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  _MomentPreview(
                    post: lead,
                    showMedia: hasMedia,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: EchoColors.lime.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(EchoRadii.pill),
                              ),
                              child: Text(
                                'LIVE',
                                style: EchoTypography.label(color: EchoColors.lime).copyWith(
                                  fontSize: 10,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${hoursLeft}h left',
                              style: EchoTypography.caption(
                                color: EchoColors.canvas.withValues(alpha: 0.55),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          count == 1 ? 'Your moment' : 'Your moments',
                          style: EchoTypography.title(color: EchoColors.canvas).copyWith(fontSize: 20),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          count == 1
                              ? 'Tap to watch full-screen'
                              : '$count clips from today · swipe up',
                          style: EchoTypography.caption(
                            color: EchoColors.canvas.withValues(alpha: 0.7),
                          ),
                        ),
                        if (count > 1) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: List.generate(count.clamp(0, 5), (i) {
                              return Container(
                                width: i == 0 ? 18 : 8,
                                height: 4,
                                margin: const EdgeInsets.only(right: 4),
                                decoration: BoxDecoration(
                                  color: i == 0 ? EchoColors.lime : EchoColors.canvas.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              );
                            }),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: EchoColors.canvas.withValues(alpha: 0.12),
                      border: Border.all(color: EchoColors.lime.withValues(alpha: 0.6), width: 2),
                    ),
                    child: const Icon(LucideIcons.chevronRight, color: EchoColors.lime, size: 22),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MomentPreview extends StatelessWidget {
  const _MomentPreview({
    required this.post,
    required this.showMedia,
  });

  final PostEntity post;
  final bool showMedia;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      height: 100,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 72,
            height: 96,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: EchoColors.canvas.withValues(alpha: 0.2), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: EchoColors.hero.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: showMedia
                ? EchoMediaImage(post.mediaUrl!, width: 72, height: 96, fit: BoxFit.cover)
                : Container(
                    color: EchoColors.hero.withValues(alpha: 0.35),
                    child: Center(
                      child: Icon(
                        post.type == 'voice' ? LucideIcons.mic : LucideIcons.image,
                        color: EchoColors.canvas.withValues(alpha: 0.8),
                        size: 28,
                      ),
                    ),
                  ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: EchoColors.canvas.withValues(alpha: 0.92),
              boxShadow: EchoShadows.soft,
            ),
            child: const Icon(LucideIcons.play, color: EchoColors.hero, size: 18),
          ),
        ],
      ),
    );
  }
}

class _TodayHeroCard extends StatelessWidget {
  const _TodayHeroCard({required this.displayName, required this.postCount});

  final String displayName;
  final int postCount;

  @override
  Widget build(BuildContext context) {
    final firstName = TodayGreeting.firstName(displayName);
    final quote = TodayGreeting.quoteForToday();

    return Container(
      padding: const EdgeInsets.all(EchoSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(EchoRadii.hero),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            EchoColors.hero.withValues(alpha: 0.92),
            EchoColors.heroDark.withValues(alpha: 0.95),
          ],
        ),
        boxShadow: EchoShadows.float,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${TodayGreeting.timeGreeting()}, $firstName',
                  style: EchoTypography.caption(color: EchoColors.canvas.withValues(alpha: 0.7)),
                ),
                const SizedBox(height: EchoSpacing.sm),
                Text(
                  '"$quote"',
                  style: EchoTypography.body(color: EchoColors.canvas.withValues(alpha: 0.92)).copyWith(
                    fontSize: 15,
                    height: 1.35,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: EchoSpacing.sm),
                Text(
                  TodayGreeting.subtitle(postCount: postCount, displayName: displayName),
                  style: EchoTypography.caption(color: EchoColors.canvas.withValues(alpha: 0.65)).copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: EchoSpacing.sm),
          const EchoMascot(variant: MascotVariant.icon, size: 64, rounded: true),
        ],
      ),
    );
  }
}

class _TodayEmptyState extends StatelessWidget {
  const _TodayEmptyState({required this.onCapture});

  final VoidCallback onCapture;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(EchoSpacing.lg),
      decoration: BoxDecoration(
        color: EchoColors.canvas.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(EchoRadii.hero),
        boxShadow: EchoShadows.card,
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(EchoRadii.lg),
            child: Image.asset(AppAssets.onboardingFeed, height: 160, width: double.infinity, fit: BoxFit.cover),
          ),
          const SizedBox(height: EchoSpacing.lg),
          const EchoText('Nothing live yet', variant: EchoTextVariant.title, textAlign: TextAlign.center),
          const SizedBox(height: EchoSpacing.xs),
          const EchoText(
            'Capture a photo, video, or voice note — it lives here for 24 hours.',
            variant: EchoTextVariant.body,
            color: EchoColors.mute,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: EchoSpacing.lg),
          EchoPressable(
            onTap: onCapture,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: EchoSpacing.xl, vertical: 14),
              decoration: BoxDecoration(
                color: EchoColors.hero,
                borderRadius: BorderRadius.circular(EchoRadii.pill),
                boxShadow: EchoShadows.soft,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.camera, color: EchoColors.canvas, size: 18),
                  const SizedBox(width: 8),
                  Text('Capture your first moment', style: EchoTypography.button(color: EchoColors.canvas)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryRing extends StatelessWidget {
  const _StoryRing({
    required this.name,
    required this.index,
    required this.hasStory,
    required this.onTap,
    this.avatarUrl,
    this.highlight = false,
    this.storyCount = 0,
  });

  final String name;
  final int index;
  final String? avatarUrl;
  final bool hasStory;
  final bool highlight;
  final int storyCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasAvatar = avatarUrl != null && avatarUrl!.isNotEmpty;

    return EchoPressable(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 68,
                height: 68,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: hasStory
                      ? const LinearGradient(colors: [EchoColors.lime, EchoColors.heroLight, EchoColors.pink])
                      : LinearGradient(colors: [EchoColors.line, EchoColors.line.withValues(alpha: 0.5)]),
                  boxShadow: highlight
                      ? [BoxShadow(color: EchoColors.lime.withValues(alpha: 0.5), blurRadius: 14, spreadRadius: 2)]
                      : null,
                ),
                child: Container(
                  decoration: const BoxDecoration(color: EchoColors.canvas, shape: BoxShape.circle),
                  clipBehavior: Clip.hardEdge,
                  child: hasAvatar
                      ? Image.network(avatarUrl!, fit: BoxFit.cover, width: 62, height: 62)
                      : const Center(child: EchoMascot(variant: MascotVariant.icon, size: 52, rounded: true)),
                ),
              ),
              if (storyCount > 1)
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: EchoColors.hero,
                      borderRadius: BorderRadius.circular(EchoRadii.pill),
                      border: Border.all(color: EchoColors.canvas, width: 2),
                    ),
                    child: Text(
                      '$storyCount',
                      style: EchoTypography.label(color: EchoColors.canvas).copyWith(fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 72,
            child: EchoText(
              name.length > 8 ? '${name.substring(0, 7)}…' : name,
              variant: EchoTextVariant.caption,
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (60 * index).ms).scale(
          begin: const Offset(0.9, 0.9),
          end: const Offset(1, 1),
          curve: EchoMotion.spring,
        ).animate(target: highlight ? 1 : 0).scale(
          begin: const Offset(1, 1),
          end: const Offset(1.06, 1.06),
          duration: 700.ms,
          curve: Curves.easeInOut,
        );
  }
}

class _FeedTabPicker extends StatelessWidget {
  const _FeedTabPicker({
    required this.tab,
    required this.myCount,
    required this.friendsCount,
    required this.onChanged,
  });

  final _FeedTab tab;
  final int myCount;
  final int friendsCount;
  final ValueChanged<_FeedTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: EchoColors.canvas.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(EchoRadii.pill),
        boxShadow: EchoShadows.soft,
        border: Border.all(color: EchoColors.line.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _FeedTabChip(
              label: 'Mine',
              count: myCount,
              selected: tab == _FeedTab.you,
              onTap: () => onChanged(_FeedTab.you),
            ),
          ),
          Expanded(
            child: _FeedTabChip(
              label: 'Friend feed',
              count: friendsCount,
              selected: tab == _FeedTab.friends,
              onTap: () => onChanged(_FeedTab.friends),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedTabChip extends StatelessWidget {
  const _FeedTabChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EchoPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EchoMotion.fast,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? EchoColors.hero : Colors.transparent,
          borderRadius: BorderRadius.circular(EchoRadii.pill),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EchoTypography.button(
                  color: selected ? EchoColors.canvas : EchoColors.ink,
                ).copyWith(fontSize: 12),
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: selected ? EchoColors.canvas.withValues(alpha: 0.25) : EchoColors.soft,
                  borderRadius: BorderRadius.circular(EchoRadii.pill),
                ),
                child: Text(
                  '$count',
                  style: EchoTypography.caption(
                    color: selected ? EchoColors.canvas : EchoColors.mute,
                  ).copyWith(fontSize: 10, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FriendsFeedEmpty extends StatelessWidget {
  const _FriendsFeedEmpty({required this.onConnect});

  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(EchoSpacing.lg),
      decoration: BoxDecoration(
        color: EchoColors.canvas.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(EchoRadii.hero),
        boxShadow: EchoShadows.card,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(EchoSpacing.lg),
            decoration: BoxDecoration(
              color: EchoColors.mint.withValues(alpha: 0.45),
              shape: BoxShape.circle,
            ),
            child: const Icon(LucideIcons.users, size: 32, color: EchoColors.ink),
          ),
          const SizedBox(height: EchoSpacing.md),
          const EchoText('No friend moments yet', variant: EchoTextVariant.title, textAlign: TextAlign.center),
          const SizedBox(height: EchoSpacing.xs),
          const EchoText(
            'Scan a friend\'s QR code to connect and see their 24h feed here.',
            variant: EchoTextVariant.body,
            color: EchoColors.mute,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: EchoSpacing.lg),
          EchoPressable(
            onTap: onConnect,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: EchoSpacing.xl, vertical: 14),
              decoration: BoxDecoration(
                color: EchoColors.hero,
                borderRadius: BorderRadius.circular(EchoRadii.pill),
                boxShadow: EchoShadows.soft,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.scanLine, color: EchoColors.canvas, size: 18),
                  const SizedBox(width: 8),
                  Text('Connect with QR', style: EchoTypography.button(color: EchoColors.canvas)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayRefreshButton extends StatelessWidget {
  const _TodayRefreshButton({
    required this.isRefreshing,
    required this.onRefresh,
  });

  final bool isRefreshing;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return EchoPressable(
      onTap: isRefreshing ? null : onRefresh,
      scale: 0.92,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: EchoColors.canvas.withValues(alpha: 0.85),
          shape: BoxShape.circle,
          boxShadow: EchoShadows.soft,
        ),
        child: isRefreshing
            ? const Padding(
                padding: EdgeInsets.all(11),
                child: CircularProgressIndicator(strokeWidth: 2, color: EchoColors.hero),
              )
            : const Icon(LucideIcons.refreshCw, size: 20, color: EchoColors.ink),
      ),
    );
  }
}
