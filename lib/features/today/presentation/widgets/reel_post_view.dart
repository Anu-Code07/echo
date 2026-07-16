import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/motion/echo_motion.dart';
import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_radii.dart';
import '../../../../core/theme/echo_typography.dart';
import '../../../../core/widgets/brand_widgets.dart';
import '../../../feed/domain/entities/post_entity.dart';
import '../../../feed/presentation/bloc/feed_bloc.dart';

class ReelPostView extends StatelessWidget {
  const ReelPostView({
    super.key,
    required this.post,
    required this.isFriendsFeed,
  });

  final PostEntity post;
  final bool isFriendsFeed;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final hours = _hoursLeft(post.expiresAt);

    return Container(
      height: screenHeight,
      color: EchoColors.ink,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _ReelMedia(post: post),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    EchoColors.ink.withValues(alpha: 0.4),
                    Colors.transparent,
                    Colors.transparent,
                    EchoColors.ink.withValues(alpha: 0.75),
                  ],
                  stops: const [0.0, 0.15, 0.6, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _ReelBadge(
                        label: '${hours}h left',
                        icon: LucideIcons.clock3,
                      ),
                      if (post.mood != null)
                        _ReelBadge(
                          label: post.mood!,
                          icon: LucideIcons.sparkles,
                        ),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: _ReelInfo(
                          post: post,
                          isFriendsFeed: isFriendsFeed,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _ReelActions(post: post),
                    ],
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

class _ReelMedia extends StatelessWidget {
  const _ReelMedia({required this.post});

  final PostEntity post;

  @override
  Widget build(BuildContext context) {
    if (post.mediaUrl != null && post.type != 'voice') {
      return Image.network(
        post.mediaUrl!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _ReelPlaceholder(type: post.type),
      );
    }
    return _ReelPlaceholder(type: post.type);
  }
}

class _ReelPlaceholder extends StatelessWidget {
  const _ReelPlaceholder({required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    final icon = switch (type) {
      'video' => LucideIcons.video,
      'voice' => LucideIcons.mic,
      _ => LucideIcons.image,
    };

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            EchoColors.hero.withValues(alpha: 0.3),
            EchoColors.pink.withValues(alpha: 0.25),
            EchoColors.mint.withValues(alpha: 0.2),
          ],
        ),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: EchoColors.canvas.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 64,
            color: EchoColors.canvas.withValues(alpha: 0.9),
          ),
        ),
      ),
    );
  }
}

class _ReelBadge extends StatelessWidget {
  const _ReelBadge({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: EchoColors.ink.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(EchoRadii.pill),
        border: Border.all(
          color: EchoColors.canvas.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: EchoColors.canvas),
          const SizedBox(width: 6),
          Text(
            label,
            style: EchoTypography.caption(color: EchoColors.canvas).copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReelInfo extends StatelessWidget {
  const _ReelInfo({
    required this.post,
    required this.isFriendsFeed,
  });

  final PostEntity post;
  final bool isFriendsFeed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: EchoColors.canvas.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              child: !isFriendsFeed
                  ? const EchoMascot(
                      variant: MascotVariant.icon,
                      size: 32,
                      rounded: true,
                    )
                  : CircleAvatar(
                      radius: 16,
                      backgroundColor: EchoColors.soft,
                      child: Icon(
                        LucideIcons.user,
                        size: 16,
                        color: EchoColors.canvas,
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                post.authorName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EchoTypography.body(color: EchoColors.canvas).copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
        if (post.caption.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            post.caption,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: EchoTypography.body(color: EchoColors.canvas).copyWith(
              height: 1.4,
              fontSize: 14,
            ),
          ),
        ],
        if (post.locationName != null && post.locationName!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                LucideIcons.mapPin,
                size: 12,
                color: EchoColors.canvas.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  post.locationName!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EchoTypography.caption(
                    color: EchoColors.canvas.withValues(alpha: 0.7),
                  ).copyWith(fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ReelActions extends StatelessWidget {
  const _ReelActions({required this.post});

  final PostEntity post;

  @override
  Widget build(BuildContext context) {
    const emojis = ['❤️', '😊', '🔥', '✨'];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...emojis.map((emoji) {
          final reactions = post.reactions.where((r) => r.emoji == emoji);
          final reacted = reactions.isNotEmpty;
          final count = reactions.length;

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _ReelActionButton(
              emoji: emoji,
              count: count,
              isActive: reacted,
              onTap: () => context.read<FeedBloc>().add(
                    FeedReactionAdded(postId: post.id, emoji: emoji),
                  ),
            ),
          );
        }),
        const SizedBox(height: 8),
        _ReelActionButton(
          icon: LucideIcons.messageCircle,
          count: 0,
          isActive: false,
          onTap: () {},
        ),
      ],
    );
  }
}

class _ReelActionButton extends StatelessWidget {
  const _ReelActionButton({
    this.emoji,
    this.icon,
    required this.count,
    required this.isActive,
    required this.onTap,
  });

  final String? emoji;
  final IconData? icon;
  final int count;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EchoPressable(
      onTap: () {
        EchoMotion.tap();
        onTap();
      },
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isActive
                  ? EchoColors.canvas.withValues(alpha: 0.25)
                  : EchoColors.ink.withValues(alpha: 0.4),
              shape: BoxShape.circle,
              border: Border.all(
                color: isActive
                    ? EchoColors.canvas.withValues(alpha: 0.6)
                    : EchoColors.canvas.withValues(alpha: 0.2),
                width: isActive ? 2 : 1,
              ),
            ),
            child: Center(
              child: emoji != null
                  ? Text(
                      emoji!,
                      style: const TextStyle(fontSize: 22),
                    )
                  : Icon(
                      icon,
                      color: EchoColors.canvas,
                      size: 22,
                    ),
            ),
          ),
          if (count > 0) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: EchoColors.canvas.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(EchoRadii.pill),
              ),
              child: Text(
                count > 999 ? '999+' : '$count',
                style: EchoTypography.caption(color: EchoColors.ink).copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

int _hoursLeft(DateTime expiresAt) {
  final diff = expiresAt.difference(DateTime.now().toUtc());
  return diff.inHours.clamp(0, 24);
}
