import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/motion/echo_motion.dart';
import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_radii.dart';
import '../../../../core/theme/echo_shadows.dart';
import '../../../../core/theme/echo_spacing.dart';
import '../../../../core/theme/echo_typography.dart';
import '../../../../core/widgets/brand_widgets.dart';
import '../../../../core/widgets/echo_button.dart';
import '../../../../core/widgets/echo_text.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../feed/domain/entities/circle_entity.dart';
import '../../../feed/presentation/bloc/feed_bloc.dart';
import '../../../stories/presentation/bloc/story_bloc.dart';
import '../../domain/repositories/capture_repository.dart';
import '../bloc/capture_bloc.dart';

class CapturePage extends StatefulWidget {
  const CapturePage({super.key});

  @override
  State<CapturePage> createState() => _CapturePageState();
}

class _CapturePageState extends State<CapturePage> {
  final _caption = TextEditingController();
  final _mood = TextEditingController();
  final _selectedCircles = <String>{};
  CaptureDestination _destination = CaptureDestination.story;
  CaptureMediaType _selectedMode = CaptureMediaType.photo;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: EchoColors.heroDeep,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
    context.read<FeedBloc>().add(const FeedLoadRequested());
  }

  @override
  void dispose() {
    _caption.dispose();
    _mood.dispose();
    super.dispose();
  }

  void _triggerCapture() {
    final bloc = context.read<CaptureBloc>();
    switch (_selectedMode) {
      case CaptureMediaType.photo:
        bloc.add(const CapturePickPhotoRequested());
      case CaptureMediaType.video:
        bloc.add(const CapturePickVideoRequested());
      case CaptureMediaType.voice:
        bloc.add(const CaptureRecordVoiceRequested());
    }
  }

  void _retake(CaptureMediaType? type) {
    if (type == null) return;
    final bloc = context.read<CaptureBloc>();
    switch (type) {
      case CaptureMediaType.photo:
        bloc.add(const CapturePickPhotoRequested());
      case CaptureMediaType.video:
        bloc.add(const CapturePickVideoRequested());
      case CaptureMediaType.voice:
        bloc.add(const CaptureRecordVoiceRequested());
    }
  }

  String _statusHint({required bool picking, required bool recording}) {
    if (picking) return 'Opening…';
    if (recording) return 'Recording your voice note…';
    return switch (_selectedMode) {
      CaptureMediaType.photo => 'Tap shutter to take a photo',
      CaptureMediaType.video => 'Tap shutter to record video',
      CaptureMediaType.voice => 'Tap shutter to record voice',
    };
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CaptureBloc, CaptureState>(
      listener: (context, state) {
        if (state is CaptureSuccess) {
          EchoMotion.success();
          if (state.destination == CaptureDestination.feed && state.post != null) {
            context.read<FeedBloc>().add(FeedOptimisticPostAdded(state.post!));
          } else if (state.destination == CaptureDestination.story && state.story != null) {
            context.read<StoryBloc>().add(StoryOptimisticAdded(state.story!));
          }
          context.go('/today');
        }
        if (state is CaptureFailure && state.message.contains('sign in again')) {
          context.read<AuthBloc>().add(const AuthSignOutRequested());
          context.go('/sign-in');
        }
      },
      child: Scaffold(
        backgroundColor: EchoColors.heroDeep,
        resizeToAvoidBottomInset: true,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const _CaptureBackdrop(),
            SafeArea(
              child: BlocBuilder<CaptureBloc, CaptureState>(
                builder: (context, state) {
                  final mediaPath = switch (state) {
                    CaptureMediaSelected(:final path) => path,
                    CaptureUploading(:final path) => path,
                    CaptureFailure(:final path) => path,
                    _ => null,
                  };
                  final mediaType = switch (state) {
                    CaptureMediaSelected(:final mediaType) => mediaType,
                    CaptureUploading(:final mediaType) => mediaType,
                    CaptureFailure(:final mediaType) => mediaType,
                    _ => null,
                  };
                  final picking = state is CapturePicking;
                  final recording = state is CaptureRecording;
                  final error = state is CaptureFailure ? state.message : null;
                  final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
                  final previewHeight = mediaPath == null
                      ? 0.0
                      : keyboardInset > 0
                          ? MediaQuery.sizeOf(context).height * 0.24
                          : MediaQuery.sizeOf(context).height * 0.32;

                  return Padding(
                    padding: EdgeInsets.only(bottom: keyboardInset),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, EchoSpacing.sm, EchoSpacing.screenH, EchoSpacing.xs),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Capture',
                                        style: EchoTypography.caption(color: EchoColors.canvas.withValues(alpha: 0.6)),
                                      ),
                                      Text(
                                        mediaPath != null ? 'Share' : 'Snap your moment',
                                        style: EchoTypography.title(color: EchoColors.canvas),
                                      ),
                                    ],
                                  ),
                                ),
                                if (mediaPath != null)
                                  IconButton(
                                    onPressed: () => _retake(mediaType),
                                    icon: const Icon(LucideIcons.rotateCcw, color: EchoColors.canvas),
                                    style: IconButton.styleFrom(backgroundColor: EchoColors.canvas.withValues(alpha: 0.12)),
                                  ),
                              ],
                            ),
                            if (mediaPath == null) ...[
                              const SizedBox(height: EchoSpacing.xs),
                              _DestinationPicker(
                                value: _destination,
                                onChanged: (d) => setState(() => _destination = d),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: EchoSpacing.screenH),
                          child: mediaPath == null
                              ? _CaptureStudio(
                                  mode: _selectedMode,
                                  busy: picking || recording,
                                  recording: recording,
                                  onModeChanged: (mode) => setState(() => _selectedMode = mode),
                                  onShutter: _triggerCapture,
                                )
                              : SingleChildScrollView(
                                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                                  padding: const EdgeInsets.only(bottom: EchoSpacing.md),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      SizedBox(
                                        height: previewHeight,
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(EchoRadii.hero),
                                              child: _MediaPreview(path: mediaPath, mediaType: mediaType!),
                                            ),
                                            Positioned(
                                              left: EchoSpacing.sm,
                                              right: EchoSpacing.sm,
                                              bottom: EchoSpacing.sm,
                                              child: _DestinationPicker(
                                                value: _destination,
                                                onChanged: (d) => setState(() => _destination = d),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: EchoSpacing.md),
                                      _ShareTextField(
                                        controller: _caption,
                                        label: _destination == CaptureDestination.story ? 'Story text' : 'Caption',
                                        hint: _destination == CaptureDestination.story
                                            ? 'Write something for your story…'
                                            : 'Write a caption…',
                                        minLines: 2,
                                      ),
                                      if (_destination == CaptureDestination.feed) ...[
                                        const SizedBox(height: EchoSpacing.sm),
                                        _ShareTextField(
                                          controller: _mood,
                                          label: 'Mood',
                                          hint: 'How are you feeling? (optional)',
                                          minLines: 1,
                                        ),
                                        const SizedBox(height: EchoSpacing.sm),
                                        Text(
                                          'Share with',
                                          style: EchoTypography.label(color: EchoColors.canvas.withValues(alpha: 0.7)),
                                        ),
                                        const SizedBox(height: EchoSpacing.xs),
                                        _CirclePicker(
                                          selected: _selectedCircles,
                                          onChanged: (id, selected) => setState(() {
                                            if (selected) {
                                              _selectedCircles.add(id);
                                            } else {
                                              _selectedCircles.remove(id);
                                            }
                                          }),
                                        ),
                                      ],
                                      const SizedBox(height: EchoSpacing.md),
                                      EchoButton(
                                        label: _destination == CaptureDestination.story ? 'Add to story' : 'Post to feed',
                                        icon: _destination == CaptureDestination.story ? LucideIcons.circle : LucideIcons.send,
                                        onPressed: () {
                                          FocusScope.of(context).unfocus();
                                          context.read<CaptureBloc>().add(
                                                CaptureSubmitRequested(
                                                  mediaPath: mediaPath,
                                                  mediaType: mediaType,
                                                        destination: _destination,
                                                        caption: _caption.text.trim(),
                                                        mood: _destination == CaptureDestination.feed &&
                                                                _mood.text.trim().isNotEmpty
                                                            ? _mood.text.trim()
                                                            : null,
                                                        circleIds: _destination == CaptureDestination.feed &&
                                                                _selectedCircles.isNotEmpty
                                                            ? _selectedCircles.toList()
                                                            : null,
                                                      ),
                                                    );
                                              },
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ),
                      if (error != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: EchoSpacing.screenH),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: EchoSpacing.md, vertical: EchoSpacing.sm),
                            decoration: BoxDecoration(
                              color: EchoColors.pink.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(EchoRadii.pill),
                            ),
                            child: EchoText(error, variant: EchoTextVariant.caption, color: EchoColors.canvas, textAlign: TextAlign.center),
                          ),
                        ),
                      if (mediaPath == null)
                        Padding(
                          padding: EdgeInsets.only(bottom: EchoSpacing.lg + MediaQuery.paddingOf(context).bottom),
                          child: Text(
                            _statusHint(picking: picking, recording: recording),
                            style: EchoTypography.caption(color: EchoColors.canvas.withValues(alpha: 0.65)),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CaptureBackdrop extends StatelessWidget {
  const _CaptureBackdrop();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-0.3, -1),
              end: Alignment(0.8, 1.2),
              colors: [Color(0xFF4338CA), Color(0xFF1E1B4B), Color(0xFF0E0F0C)],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
        ),
        Positioned(
          top: 60,
          right: -50,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(shape: BoxShape.circle, color: EchoColors.heroLight.withValues(alpha: 0.18)),
          ),
        ),
        Positioned(
          top: 220,
          left: -60,
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(shape: BoxShape.circle, color: EchoColors.lime.withValues(alpha: 0.1)),
          ),
        ),
        Positioned(
          bottom: 100,
          right: 20,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(shape: BoxShape.circle, color: EchoColors.pink.withValues(alpha: 0.12)),
          ),
        ),
        Positioned.fill(child: CustomPaint(painter: _GridPainter())),
      ],
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = EchoColors.canvas.withValues(alpha: 0.03)
      ..strokeWidth = 1;
    const step = 32.0;
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CaptureStudio extends StatelessWidget {
  const _CaptureStudio({
    required this.mode,
    required this.busy,
    required this.recording,
    required this.onModeChanged,
    required this.onShutter,
  });

  final CaptureMediaType mode;
  final bool busy;
  final bool recording;
  final ValueChanged<CaptureMediaType> onModeChanged;
  final VoidCallback onShutter;

  Color get _accent => switch (mode) {
        CaptureMediaType.photo => EchoColors.yellow,
        CaptureMediaType.video => EchoColors.mint,
        CaptureMediaType.voice => EchoColors.pink,
      };

  IconData get _shutterIcon => switch (mode) {
        CaptureMediaType.photo => LucideIcons.camera,
        CaptureMediaType.video => LucideIcons.video,
        CaptureMediaType.voice => LucideIcons.mic,
      };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                margin: const EdgeInsets.only(top: EchoSpacing.xs, bottom: EchoSpacing.sm),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(EchoRadii.hero),
                  border: Border.all(color: EchoColors.canvas.withValues(alpha: 0.12), width: 1.5),
                  color: EchoColors.canvas.withValues(alpha: 0.04),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(EchoRadii.hero),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned(
                        top: 16,
                        left: 16,
                        child: _ViewfinderCorner(rotation: 0),
                      ),
                      Positioned(
                        top: 16,
                        right: 16,
                        child: _ViewfinderCorner(rotation: 1.5708),
                      ),
                      Positioned(
                        bottom: 16,
                        left: 16,
                        child: _ViewfinderCorner(rotation: -1.5708),
                      ),
                      Positioned(
                        bottom: 16,
                        right: 16,
                        child: _ViewfinderCorner(rotation: 3.14159),
                      ),
                      Center(
                        child: Opacity(
                          opacity: 0.2,
                          child: EchoMascot(variant: MascotVariant.icon, size: 100, rounded: true),
                        ),
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(duration: 400.ms),
              if (recording)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: EchoColors.pink.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(EchoRadii.pill),
                    boxShadow: EchoShadows.soft,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(color: EchoColors.canvas, shape: BoxShape.circle),
                      ).animate(onPlay: (c) => c.repeat(reverse: true)).fade(begin: 1, end: 0.3, duration: 600.ms),
                      const SizedBox(width: 8),
                      Text('Recording…', style: EchoTypography.button(color: EchoColors.ink).copyWith(fontSize: 13)),
                    ],
                  ),
                ).animate().fadeIn(),
              _ShutterButton(
                accent: _accent,
                icon: _shutterIcon,
                busy: busy,
                recording: recording,
                onTap: busy ? null : onShutter,
              ),
            ],
          ),
        ),
        const SizedBox(height: EchoSpacing.md),
        Row(
          children: [
            _CaptureModeChip(
              label: 'Photo',
              icon: LucideIcons.camera,
              accent: EchoColors.yellow,
              selected: mode == CaptureMediaType.photo,
              onTap: busy ? null : () => onModeChanged(CaptureMediaType.photo),
            ),
            const SizedBox(width: EchoSpacing.sm),
            _CaptureModeChip(
              label: 'Video',
              icon: LucideIcons.video,
              accent: EchoColors.mint,
              selected: mode == CaptureMediaType.video,
              onTap: busy ? null : () => onModeChanged(CaptureMediaType.video),
            ),
            const SizedBox(width: EchoSpacing.sm),
            _CaptureModeChip(
              label: 'Voice',
              icon: LucideIcons.mic,
              accent: EchoColors.pink,
              selected: mode == CaptureMediaType.voice,
              onTap: busy ? null : () => onModeChanged(CaptureMediaType.voice),
            ),
          ],
        ).animate().fadeIn(delay: 120.ms).slideY(begin: 0.08, end: 0, curve: EchoMotion.spring),
        const SizedBox(height: EchoSpacing.sm),
      ],
    );
  }
}

class _ViewfinderCorner extends StatelessWidget {
  const _ViewfinderCorner({required this.rotation});

  final double rotation;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation,
      child: CustomPaint(
        size: const Size(28, 28),
        painter: _CornerPainter(color: EchoColors.lime.withValues(alpha: 0.8)),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  _CornerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset.zero, Offset(size.width, 0), paint);
    canvas.drawLine(Offset.zero, Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant _CornerPainter oldDelegate) => oldDelegate.color != color;
}

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({
    required this.accent,
    required this.icon,
    required this.busy,
    required this.recording,
    this.onTap,
  });

  final Color accent;
  final IconData icon;
  final bool busy;
  final bool recording;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return EchoPressable(
      onTap: onTap,
      scale: 0.94,
      child: SizedBox(
        width: 112,
        height: 112,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: accent.withValues(alpha: 0.45), width: 2),
              ),
            ).animate(onPlay: (c) => c.repeat()).scale(
                  begin: const Offset(1, 1),
                  end: const Offset(1.12, 1.12),
                  duration: 1600.ms,
                  curve: Curves.easeInOut,
                ),
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: accent, width: 3),
                boxShadow: [
                  BoxShadow(color: accent.withValues(alpha: 0.35), blurRadius: 24, spreadRadius: 2),
                ],
              ),
            ),
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: recording ? EchoColors.pink : EchoColors.canvas,
                boxShadow: EchoShadows.float,
              ),
              child: busy
                  ? const Padding(
                      padding: EdgeInsets.all(22),
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: EchoColors.hero),
                    )
                  : Icon(icon, size: 32, color: EchoColors.hero),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.9, 0.9), curve: EchoMotion.spring);
  }
}

class _CaptureModeChip extends StatelessWidget {
  const _CaptureModeChip({
    required this.label,
    required this.icon,
    required this.accent,
    required this.selected,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final Color accent;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: EchoPressable(
        onTap: onTap,
        scale: 0.97,
        child: AnimatedContainer(
          duration: EchoMotion.fast,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? accent : EchoColors.canvas.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(EchoRadii.lg),
            border: Border.all(
              color: selected ? accent : EchoColors.canvas.withValues(alpha: 0.12),
              width: selected ? 2 : 1,
            ),
            boxShadow: selected ? [BoxShadow(color: accent.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4))] : null,
          ),
          child: Column(
            children: [
              Icon(icon, size: 22, color: selected ? EchoColors.ink : EchoColors.canvas.withValues(alpha: 0.85)),
              const SizedBox(height: 6),
              Text(
                label,
                style: EchoTypography.button(
                  color: selected ? EchoColors.ink : EchoColors.canvas.withValues(alpha: 0.85),
                ).copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MediaPreview extends StatelessWidget {
  const _MediaPreview({required this.path, required this.mediaType});

  final String path;
  final CaptureMediaType mediaType;

  @override
  Widget build(BuildContext context) {
    return switch (mediaType) {
      CaptureMediaType.photo => Image.file(File(path), width: double.infinity, height: double.infinity, fit: BoxFit.cover),
      CaptureMediaType.video => Container(
          color: EchoColors.heroDark,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: EchoColors.canvas.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: const Icon(LucideIcons.play, size: 36, color: EchoColors.canvas),
              ),
              const SizedBox(height: EchoSpacing.sm),
              EchoText('Video ready', variant: EchoTextVariant.body, color: EchoColors.canvas),
            ],
          ),
        ),
      CaptureMediaType.voice => Container(
          color: EchoColors.heroDark,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: EchoColors.pink.withValues(alpha: 0.35), shape: BoxShape.circle),
                child: const Icon(LucideIcons.mic, size: 36, color: EchoColors.canvas),
              ),
              const SizedBox(height: EchoSpacing.sm),
              const EchoText('Voice note ready', variant: EchoTextVariant.body, color: EchoColors.canvas),
            ],
          ),
        ),
    };
  }
}

class _DestinationPicker extends StatelessWidget {
  const _DestinationPicker({required this.value, required this.onChanged});

  final CaptureDestination value;
  final ValueChanged<CaptureDestination>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: EchoColors.canvas.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(EchoRadii.pill),
        border: Border.all(color: EchoColors.canvas.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _DestinationChip(
              label: 'Story',
              icon: LucideIcons.circle,
              selected: value == CaptureDestination.story,
              onTap: onChanged == null ? null : () => onChanged!(CaptureDestination.story),
            ),
          ),
          Expanded(
            child: _DestinationChip(
              label: 'Feed',
              icon: LucideIcons.layoutGrid,
              selected: value == CaptureDestination.feed,
              onTap: onChanged == null ? null : () => onChanged!(CaptureDestination.feed),
            ),
          ),
        ],
      ),
    );
  }
}

class _DestinationChip extends StatelessWidget {
  const _DestinationChip({
    required this.label,
    required this.icon,
    required this.selected,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return EchoPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EchoMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? EchoColors.canvas : Colors.transparent,
          borderRadius: BorderRadius.circular(EchoRadii.pill),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: selected ? EchoColors.hero : EchoColors.canvas.withValues(alpha: 0.7)),
            const SizedBox(width: 8),
            Text(
              label,
              style: EchoTypography.button(
                color: selected ? EchoColors.ink : EchoColors.canvas,
              ).copyWith(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareTextField extends StatelessWidget {
  const _ShareTextField({
    required this.controller,
    required this.label,
    required this.hint,
    this.minLines = 2,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final int minLines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(EchoSpacing.md, EchoSpacing.md, EchoSpacing.md, EchoSpacing.md),
      decoration: BoxDecoration(
        color: EchoColors.canvas,
        borderRadius: BorderRadius.circular(EchoRadii.lg),
        border: Border.all(color: EchoColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: EchoTypography.label(color: EchoColors.mute).copyWith(fontSize: 12, letterSpacing: 0.3),
          ),
          const SizedBox(height: EchoSpacing.sm),
          TextField(
            controller: controller,
            style: EchoTypography.body(color: EchoColors.ink).copyWith(fontSize: 18, height: 1.4),
            cursorColor: EchoColors.hero,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: EchoTypography.body(color: EchoColors.mute).copyWith(fontSize: 18),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: EchoSpacing.sm),
              isCollapsed: false,
            ),
            minLines: minLines,
            maxLines: minLines + 2,
            textCapitalization: TextCapitalization.sentences,
          ),
        ],
      ),
    );
  }
}

class _CirclePicker extends StatelessWidget {
  const _CirclePicker({required this.selected, required this.onChanged});

  final Set<String> selected;
  final void Function(String id, bool selected) onChanged;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedBloc, FeedState>(
      builder: (context, state) {
        final circles = switch (state) {
          FeedLoaded(:final circles) => circles,
          FeedEmpty(:final circles) => circles,
          _ => <CircleEntity>[],
        };
        if (circles.isEmpty) return const SizedBox.shrink();

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: circles.map((c) {
            final active = selected.contains(c.id);
            return FilterChip(
              label: Text(
                c.name,
                style: EchoTypography.button(
                  color: active ? EchoColors.ink : EchoColors.ink.withValues(alpha: 0.9),
                ).copyWith(fontSize: 13),
              ),
              selected: active,
              onSelected: (v) => onChanged(c.id, v),
              selectedColor: EchoColors.mint,
              backgroundColor: EchoColors.canvas,
              checkmarkColor: EchoColors.ink,
              side: BorderSide(
                color: active ? EchoColors.mint : EchoColors.line,
                width: active ? 2 : 1,
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
