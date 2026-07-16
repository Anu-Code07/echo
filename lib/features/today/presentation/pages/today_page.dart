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
import '../../../../core/widgets/echo_skeleton.dart';
import '../../../../core/widgets/echo_text.dart';
import '../../../feed/domain/entities/post_entity.dart';
import '../../../feed/presentation/bloc/feed_bloc.dart';
import '../../../feed/presentation/bloc/profile_bloc.dart';
import '../../../stories/domain/entities/story_entity.dart';
import '../../../stories/presentation/bloc/story_bloc.dart';
import '../widgets/feed_post_tile.dart';
import '../widgets/reel_post_view.dart';
import '../widgets/today_greeting.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({super.key});

  @override
  State<TodayPage> createState() => _TodayPageState();
}

enum _FeedTab { you, friends }

class _TodayPageState extends State<TodayPage> {
  _FeedTab _feedTab = _FeedTab.you;
  bool _showReelsFeed = false;
  final PageController _pageController = PageController();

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
                            EchoPressable(
                              onTap: () {
                                context.read<FeedBloc>().add(const FeedLoadRequested());
                                EchoMotion.tap();
                              },
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: EchoColors.canvas.withValues(alpha: 0.85),
                                  shape: BoxShape.circle,
                                  boxShadow: EchoShadows.soft,
                                ),
                                child: const Icon(LucideIcons.refreshCw, size: 20, color: EchoColors.ink),
                              ),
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
                                      ownGroup = storyState.groups.where((g) => g.isOwn).firstOrNull;
                                    }

                                    return Row(
                                      children: [
                                        if (ownGroup != null && ownGroup.hasActiveStories)
                                          _StoryRing(
                                            name: storyName,
                                            avatarUrl: avatarUrl,
                                            hasStory: true,
                                            index: 0,
                                            onTap: () => context.push('/story-viewer', extra: ownGroup),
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
                            child: EchoPressable(
                              onTap: () {
                                setState(() => _showReelsFeed = true);
                                EchoMotion.tap();
                              },
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      EchoColors.hero,
                                      EchoColors.pink.withValues(alpha: 0.8),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(EchoRadii.hero),
                                  boxShadow: EchoShadows.float,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(LucideIcons.play, color: EchoColors.canvas, size: 24),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Watch ${posts.length} ${posts.length == 1 ? 'moment' : 'moments'}',
                                      style: EchoTypography.body(color: EchoColors.canvas).copyWith(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                          color: EchoColors.ink.withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: EchoColors.canvas.withValues(alpha: 0.2),
                          ),
                        ),
                        child: const Icon(
                          LucideIcons.x,
                          color: EchoColors.canvas,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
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
            ],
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
        padding: const EdgeInsets.symmetric(vertical: 8),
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
  });

  final String name;
  final int index;
  final String? avatarUrl;
  final bool hasStory;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasAvatar = avatarUrl != null && avatarUrl!.isNotEmpty;

    return EchoPressable(
      onTap: onTap,
      child: Column(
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
            ),
            child: Container(
              decoration: const BoxDecoration(color: EchoColors.canvas, shape: BoxShape.circle),
              clipBehavior: Clip.hardEdge,
              child: hasAvatar
                  ? Image.network(avatarUrl!, fit: BoxFit.cover, width: 62, height: 62)
                  : const Center(child: EchoMascot(variant: MascotVariant.icon, size: 52, rounded: true)),
            ),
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
    ).animate().fadeIn(delay: (60 * index).ms).scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1), curve: EchoMotion.spring);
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
