import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/motion/echo_motion.dart';
import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_radii.dart';
import '../../../../core/theme/echo_shadows.dart';
import '../../../../core/theme/echo_typography.dart';
import '../../../../core/widgets/brand_widgets.dart';
import '../../../../core/widgets/echo_blobs.dart';
import '../../../feed/domain/entities/post_entity.dart';
import '../../../feed/presentation/bloc/feed_bloc.dart';

/// Pinterest-style pin for the staggered masonry feed.
class FeedPostTile extends StatelessWidget {
  const FeedPostTile({
    super.key,
    required this.post,
    required this.index,
    required this.isFriendsFeed,
  });

  final PostEntity post;
  final int index;
  final bool isFriendsFeed;

  static const _accents = [
    EchoColors.yellow,
    EchoColors.mint,
    EchoColors.pink,
    EchoColors.blue,
    EchoColors.lime,
    EchoColors.heroLight,
  ];

  /// Staggered image heights — Pinterest masonry feel.
  static double aspectForIndex(int index) {
    const ratios = [0.62, 0.95, 0.72, 1.15, 0.68, 1.05, 0.8, 1.28];
    return ratios[index % ratios.length];
  }

  Color get _accent => _accents[index % _accents.length];

  @override
  Widget build(BuildContext context) {
    final aspect = aspectForIndex(index);
    final hours = _hoursLeft(post.expiresAt);

    return Container(
      decoration: BoxDecoration(
        color: EchoColors.canvas,
        borderRadius: BorderRadius.circular(EchoRadii.lg),
        boxShadow: EchoShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: aspect,
                child: _PinMedia(post: post, accent: _accent),
              ),
              Positioned(
                top: -12,
                right: index.isEven ? -8 : null,
                left: index.isOdd ? -8 : null,
                child: EchoBlob(
                  color: _accent.withValues(alpha: 0.5),
                  size: 48,
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: _PinBadge(
                  label: '${hours}h',
                  icon: LucideIcons.clock3,
                ),
              ),
              if (post.type == 'video')
                const Positioned.fill(
                  child: Center(
                    child: _PinBadge(label: 'Video', icon: LucideIcons.play, large: true),
                  ),
                ),
              if (post.type == 'voice')
                const Positioned.fill(
                  child: Center(
                    child: _PinBadge(label: 'Voice', icon: LucideIcons.mic, large: true),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (post.caption.isNotEmpty)
                  Text(
                    post.caption,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: EchoTypography.body().copyWith(
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                      fontSize: 13,
                    ),
                  ),
                if (post.mood != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _accent.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(EchoRadii.pill),
                    ),
                    child: Text(
                      post.mood!,
                      style: EchoTypography.caption().copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: !isFriendsFeed
                          ? const EchoMascot(variant: MascotVariant.icon, size: 22, rounded: true)
                          : CircleAvatar(
                              radius: 11,
                              backgroundColor: EchoColors.soft,
                              child: Icon(LucideIcons.user, size: 11, color: EchoColors.mute),
                            ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        post.authorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EchoTypography.caption(color: EchoColors.mute).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _PinReactions(post: post),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PinMedia extends StatelessWidget {
  const _PinMedia({required this.post, required this.accent});

  final PostEntity post;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (post.mediaUrl != null) {
      return Image.network(
        post.mediaUrl!,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _PinPlaceholder(type: post.type, accent: accent),
      );
    }
    return _PinPlaceholder(type: post.type, accent: accent);
  }
}

class _PinPlaceholder extends StatelessWidget {
  const _PinPlaceholder({required this.type, required this.accent});

  final String type;
  final Color accent;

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
            accent,
            accent.withValues(alpha: 0.6),
            EchoColors.hero.withValues(alpha: 0.25),
          ],
        ),
      ),
      child: Center(
        child: Icon(icon, size: 28, color: EchoColors.ink.withValues(alpha: 0.45)),
      ),
    );
  }
}

class _PinBadge extends StatelessWidget {
  const _PinBadge({
    required this.label,
    required this.icon,
    this.large = false,
  });

  final String label;
  final IconData icon;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: large ? 12 : 8, vertical: large ? 8 : 4),
      decoration: BoxDecoration(
        color: EchoColors.ink.withValues(alpha: large ? 0.45 : 0.55),
        borderRadius: BorderRadius.circular(EchoRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: large ? 14 : 10, color: EchoColors.canvas),
          const SizedBox(width: 4),
          Text(
            label,
            style: EchoTypography.caption(color: EchoColors.canvas).copyWith(
              fontSize: large ? 11 : 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PinReactions extends StatelessWidget {
  const _PinReactions({required this.post});

  final PostEntity post;

  @override
  Widget build(BuildContext context) {
    const emojis = ['❤️', '😊', '🔥', '✨'];

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: emojis.map((emoji) {
        final reacted = post.reactions.any((r) => r.emoji == emoji);
        return EchoPressable(
          onTap: () => context.read<FeedBloc>().add(FeedReactionAdded(postId: post.id, emoji: emoji)),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: reacted ? EchoColors.hero.withValues(alpha: 0.12) : EchoColors.soft,
              borderRadius: BorderRadius.circular(EchoRadii.pill),
              border: reacted ? Border.all(color: EchoColors.hero.withValues(alpha: 0.35)) : null,
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 13)),
          ),
        );
      }).toList(),
    );
  }
}

int _hoursLeft(DateTime expiresAt) {
  final diff = expiresAt.difference(DateTime.now().toUtc());
  return diff.inHours.clamp(0, 24);
}
