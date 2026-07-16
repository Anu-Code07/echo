import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_radii.dart';
import '../../../../core/theme/echo_spacing.dart';
import '../../../../core/theme/echo_typography.dart';
import '../../../../core/widgets/brand_widgets.dart';
import '../../domain/entities/story_entity.dart';

class StoryViewerPage extends StatefulWidget {
  const StoryViewerPage({super.key, required this.group, this.initialIndex = 0});

  final StoryGroupEntity group;
  final int initialIndex;

  @override
  State<StoryViewerPage> createState() => _StoryViewerPageState();
}

class _StoryViewerPageState extends State<StoryViewerPage> {
  late int _index;
  Timer? _timer;
  double _progress = 0;
  bool _paused = false;

  static const _segmentDuration = Duration(seconds: 5);

  StoryEntity get _current => widget.group.stories[_index];

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.group.stories.length - 1);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _progress = 0;
    if (_current.type == 'video') return;

    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (_paused) return;
      setState(() => _progress += 50 / _segmentDuration.inMilliseconds);
      if (_progress >= 1) _next();
    });
  }

  void _next() {
    _timer?.cancel();
    if (_index >= widget.group.stories.length - 1) {
      context.pop();
      return;
    }
    setState(() {
      _index++;
      _progress = 0;
    });
    _startTimer();
  }

  void _previous() {
    _timer?.cancel();
    if (_index == 0) {
      setState(() => _progress = 0);
      _startTimer();
      return;
    }
    setState(() {
      _index--;
      _progress = 0;
    });
    _startTimer();
  }

  void _onTapDown(TapDownDetails details, double width) {
    final x = details.globalPosition.dx;
    if (x < width * 0.3) {
      _previous();
    } else {
      _next();
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => _onTapDown(d, width),
        onLongPressStart: (_) => setState(() => _paused = true),
        onLongPressEnd: (_) => setState(() => _paused = false),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _StorySlide(story: _current),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [Colors.black.withValues(alpha: 0.55), Colors.transparent],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(EchoSpacing.sm, EchoSpacing.sm, EchoSpacing.sm, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: List.generate(widget.group.stories.length, (i) {
                        final value = i < _index ? 1.0 : i == _index ? _progress.clamp(0.0, 1.0) : 0.0;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: i == widget.group.stories.length - 1 ? 0 : 4),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(EchoRadii.pill),
                              child: LinearProgressIndicator(
                                value: value,
                                minHeight: 3,
                                backgroundColor: EchoColors.canvas.withValues(alpha: 0.25),
                                color: EchoColors.canvas,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: EchoSpacing.md),
                    Row(
                      children: [
                        _StoryAvatar(avatarUrl: widget.group.avatarUrl, size: 36),
                        const SizedBox(width: EchoSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.group.authorName, style: EchoTypography.button(color: EchoColors.canvas)),
                              Text(
                                _timeAgo(_current.createdAt),
                                style: EchoTypography.caption(color: EchoColors.canvas.withValues(alpha: 0.7)),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => context.pop(),
                          icon: const Icon(LucideIcons.x, color: EchoColors.canvas),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_current.caption.isNotEmpty)
              Positioned(
                left: EchoSpacing.screenH,
                right: EchoSpacing.screenH,
                bottom: MediaQuery.paddingOf(context).bottom + 48,
                child: Text(
                  _current.caption,
                  style: EchoTypography.body(color: EchoColors.canvas).copyWith(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().toUtc().difference(time.toUtc());
    if (diff.inHours >= 1) return '${diff.inHours}h ago';
    if (diff.inMinutes >= 1) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}

class _StorySlide extends StatelessWidget {
  const _StorySlide({required this.story});

  final StoryEntity story;

  @override
  Widget build(BuildContext context) {
    return switch (story.type) {
      'photo' => Image.network(story.mediaUrl, fit: BoxFit.contain, width: double.infinity, height: double.infinity),
      'video' => ColoredBox(
          color: EchoColors.heroDeep,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: EchoColors.canvas.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: const Icon(LucideIcons.play, size: 48, color: EchoColors.canvas),
              ),
              const SizedBox(height: EchoSpacing.md),
              Text('Video story', style: EchoTypography.body(color: EchoColors.canvas)),
              const SizedBox(height: EchoSpacing.xs),
              Text('Tap to continue', style: EchoTypography.caption(color: EchoColors.canvas.withValues(alpha: 0.6))),
            ],
          ),
        ),
      _ => ColoredBox(
          color: EchoColors.heroDeep,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: EchoColors.pink.withValues(alpha: 0.35), shape: BoxShape.circle),
                child: const Icon(LucideIcons.mic, size: 48, color: EchoColors.canvas),
              ),
              const SizedBox(height: EchoSpacing.md),
              Text('Voice story', style: EchoTypography.body(color: EchoColors.canvas)),
            ],
          ),
        ),
    };
  }
}

class _StoryAvatar extends StatelessWidget {
  const _StoryAvatar({required this.avatarUrl, required this.size});

  final String? avatarUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hasAvatar = avatarUrl != null && avatarUrl!.isNotEmpty;
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: hasAvatar
            ? Image.network(avatarUrl!, fit: BoxFit.cover)
            : EchoMascot(variant: MascotVariant.icon, size: size, rounded: true),
      ),
    );
  }
}
