import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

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

  @override
  Widget build(BuildContext context) {
    return BlocListener<CaptureBloc, CaptureState>(
      listener: (context, state) {
        if (state is CaptureSuccess) {
          EchoMotion.success();
          if (state.destination == CaptureDestination.feed) {
            context.read<FeedBloc>().add(const FeedLoadRequested());
          } else {
            context.read<StoryBloc>().add(const StoryLoadRequested());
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
                  final uploading = state is CaptureUploading;
                  final picking = state is CapturePicking;
                  final recording = state is CaptureRecording;
                  final error = state is CaptureFailure ? state.message : null;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, EchoSpacing.sm, EchoSpacing.screenH, 0),
                        child: Row(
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
                                    'One tap. Real life.',
                                    style: EchoTypography.title(color: EchoColors.canvas),
                                  ),
                                ],
                              ),
                            ),
                            if (mediaPath != null)
                              IconButton(
                                onPressed: uploading ? null : () => _retake(mediaType),
                                icon: const Icon(LucideIcons.rotateCcw, color: EchoColors.canvas),
                                style: IconButton.styleFrom(backgroundColor: EchoColors.canvas.withValues(alpha: 0.12)),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(EchoSpacing.screenH),
                          child: mediaPath == null
                              ? _CaptureModeBento(
                                  busy: picking || recording,
                                  recording: recording,
                                  onPhoto: () => context.read<CaptureBloc>().add(const CapturePickPhotoRequested()),
                                  onVideo: () => context.read<CaptureBloc>().add(const CapturePickVideoRequested()),
                                  onVoice: () => context.read<CaptureBloc>().add(const CaptureRecordVoiceRequested()),
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(EchoRadii.hero),
                                  child: _MediaPreview(path: mediaPath, mediaType: mediaType!),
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
                      if (mediaPath != null) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, EchoSpacing.md, EchoSpacing.screenH, 0),
                          child: _DestinationPicker(
                            value: _destination,
                            onChanged: uploading ? null : (d) => setState(() => _destination = d),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, EchoSpacing.sm, EchoSpacing.screenH, 0),
                          child: Container(
                            padding: const EdgeInsets.all(EchoSpacing.md),
                            decoration: BoxDecoration(
                              color: EchoColors.canvas.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(EchoRadii.lg),
                              border: Border.all(color: EchoColors.canvas.withValues(alpha: 0.08)),
                            ),
                            child: Column(
                              children: [
                                TextField(
                                  controller: _caption,
                                  style: EchoTypography.body(color: EchoColors.canvas),
                                  decoration: InputDecoration(
                                    hintText: _destination == CaptureDestination.story ? 'Add text to story…' : 'Caption…',
                                    hintStyle: EchoTypography.body(color: EchoColors.canvas.withValues(alpha: 0.45)),
                                    border: InputBorder.none,
                                    isDense: true,
                                  ),
                                  maxLines: 2,
                                ),
                                if (_destination == CaptureDestination.feed) ...[
                                  Divider(color: EchoColors.canvas.withValues(alpha: 0.1), height: 16),
                                  TextField(
                                    controller: _mood,
                                    style: EchoTypography.body(color: EchoColors.canvas),
                                    decoration: InputDecoration(
                                      hintText: 'Mood (optional)',
                                      hintStyle: EchoTypography.body(color: EchoColors.canvas.withValues(alpha: 0.45)),
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        if (_destination == CaptureDestination.feed)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: EchoSpacing.screenH, vertical: EchoSpacing.sm),
                            child: _CirclePicker(
                              selected: _selectedCircles,
                              onChanged: (id, selected) => setState(() {
                                if (selected) {
                                  _selectedCircles.add(id);
                                } else {
                                  _selectedCircles.remove(id);
                                }
                              }),
                            ),
                          ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(EchoSpacing.screenH, 0, EchoSpacing.screenH, EchoSpacing.md + MediaQuery.paddingOf(context).bottom),
                          child: EchoButton(
                            label: uploading
                                ? 'Sharing…'
                                : _destination == CaptureDestination.story
                                    ? 'Add to story'
                                    : 'Post to feed',
                            loading: uploading,
                            icon: _destination == CaptureDestination.story ? LucideIcons.circle : LucideIcons.send,
                            onPressed: uploading || mediaType == null
                                ? null
                                : () => context.read<CaptureBloc>().add(
                                      CaptureSubmitRequested(
                                        mediaPath: mediaPath,
                                        mediaType: mediaType,
                                        destination: _destination,
                                        caption: _caption.text.trim(),
                                        mood: _destination == CaptureDestination.feed && _mood.text.trim().isNotEmpty
                                            ? _mood.text.trim()
                                            : null,
                                        circleIds: _destination == CaptureDestination.feed && _selectedCircles.isNotEmpty
                                            ? _selectedCircles.toList()
                                            : null,
                                      ),
                                    ),
                          ),
                        ),
                      ] else
                        Padding(
                          padding: EdgeInsets.only(bottom: EchoSpacing.lg + MediaQuery.paddingOf(context).bottom),
                          child: EchoText(
                            picking ? 'Opening camera…' : recording ? 'Recording…' : 'Choose a format below',
                            variant: EchoTextVariant.caption,
                            color: EchoColors.canvas.withValues(alpha: 0.5),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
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
              colors: [Color(0xFF312E81), Color(0xFF1E1B4B), Color(0xFF0E0F0C)],
              stops: [0.0, 0.55, 1.0],
            ),
          ),
        ),
        Positioned(
          top: 80,
          right: -30,
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(shape: BoxShape.circle, color: EchoColors.heroLight.withValues(alpha: 0.12)),
          ),
        ),
        Positioned(
          bottom: 120,
          left: -40,
          child: Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(shape: BoxShape.circle, color: EchoColors.pink.withValues(alpha: 0.08)),
          ),
        ),
      ],
    );
  }
}

class _CaptureModeBento extends StatelessWidget {
  const _CaptureModeBento({
    required this.busy,
    required this.recording,
    required this.onPhoto,
    required this.onVideo,
    required this.onVoice,
  });

  final bool busy;
  final bool recording;
  final VoidCallback onPhoto;
  final VoidCallback onVideo;
  final VoidCallback onVoice;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 3,
                child: _CaptureTile(
                  label: 'Photo',
                  icon: LucideIcons.camera,
                  accent: EchoColors.yellow,
                  large: true,
                  onTap: busy ? null : onPhoto,
                ).animate().fadeIn(delay: 80.ms).slideY(begin: 0.06, end: 0, curve: EchoMotion.spring),
              ),
              const SizedBox(width: EchoSpacing.sm),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Expanded(
                      child: _CaptureTile(
                        label: 'Video',
                        icon: LucideIcons.video,
                        accent: EchoColors.mint,
                        onTap: busy ? null : onVideo,
                      ).animate().fadeIn(delay: 140.ms).slideY(begin: 0.06, end: 0, curve: EchoMotion.spring),
                    ),
                    const SizedBox(height: EchoSpacing.sm),
                    Expanded(
                      child: _CaptureTile(
                        label: 'Voice',
                        icon: LucideIcons.mic,
                        accent: EchoColors.pink,
                        recording: recording,
                        onTap: busy ? null : onVoice,
                      ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.06, end: 0, curve: EchoMotion.spring),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: EchoSpacing.md),
        Expanded(
          flex: 2,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(EchoRadii.hero),
                  border: Border.all(color: EchoColors.canvas.withValues(alpha: 0.06)),
                  color: EchoColors.canvas.withValues(alpha: 0.04),
                ),
              ),
              const Opacity(opacity: 0.35, child: EchoMascot(variant: MascotVariant.icon, size: 88, rounded: true)),
              Positioned(
                bottom: EchoSpacing.md,
                child: EchoPressable(
                  onTap: busy ? null : onPhoto,
                  scale: 0.92,
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: EchoColors.canvas,
                      boxShadow: EchoShadows.float,
                      border: Border.all(color: EchoColors.lime, width: 3),
                    ),
                    child: const Icon(LucideIcons.aperture, color: EchoColors.hero, size: 30),
                  ),
                ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                      begin: const Offset(1, 1),
                      end: const Offset(1.04, 1.04),
                      duration: 1800.ms,
                      curve: Curves.easeInOut,
                    ),
              ),
            ],
          ).animate().fadeIn(delay: 260.ms),
        ),
      ],
    );
  }
}

class _CaptureTile extends StatelessWidget {
  const _CaptureTile({
    required this.label,
    required this.icon,
    required this.accent,
    required this.onTap,
    this.large = false,
    this.recording = false,
  });

  final String label;
  final IconData icon;
  final Color accent;
  final VoidCallback? onTap;
  final bool large;
  final bool recording;

  @override
  Widget build(BuildContext context) {
    return EchoPressable(
      onTap: onTap,
      scale: 0.96,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(large ? EchoSpacing.lg : EchoSpacing.md),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(EchoRadii.lg),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              accent.withValues(alpha: 0.95),
              accent.withValues(alpha: 0.65),
            ],
          ),
          boxShadow: EchoShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: EchoColors.canvas.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(EchoRadii.sm),
              ),
              child: Icon(icon, size: large ? 26 : 20, color: EchoColors.ink),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: EchoTypography.button(color: EchoColors.ink).copyWith(fontSize: large ? 18 : 14),
                ),
                if (recording)
                  Text('Recording…', style: EchoTypography.caption(color: EchoColors.ink.withValues(alpha: 0.7))),
              ],
            ),
          ],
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
              subtitle: '24h · like Instagram',
              icon: LucideIcons.circle,
              selected: value == CaptureDestination.story,
              onTap: onChanged == null ? null : () => onChanged!(CaptureDestination.story),
            ),
          ),
          Expanded(
            child: _DestinationChip(
              label: 'Feed',
              subtitle: 'Post to your timeline',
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
    required this.subtitle,
    required this.icon,
    required this.selected,
    this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return EchoPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EchoMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? EchoColors.canvas : Colors.transparent,
          borderRadius: BorderRadius.circular(EchoRadii.pill),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: selected ? EchoColors.hero : EchoColors.canvas.withValues(alpha: 0.7)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: EchoTypography.button(
                      color: selected ? EchoColors.ink : EchoColors.canvas,
                    ).copyWith(fontSize: 13),
                  ),
                  Text(
                    subtitle,
                    style: EchoTypography.caption(
                      color: selected ? EchoColors.mute : EchoColors.canvas.withValues(alpha: 0.55),
                    ).copyWith(fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
              label: Text(c.name, style: TextStyle(color: active ? EchoColors.ink : EchoColors.canvas)),
              selected: active,
              onSelected: (v) => onChanged(c.id, v),
              selectedColor: EchoColors.mint,
              backgroundColor: EchoColors.canvas.withValues(alpha: 0.12),
              checkmarkColor: EchoColors.ink,
              side: BorderSide(color: EchoColors.canvas.withValues(alpha: 0.15)),
            );
          }).toList(),
        );
      },
    );
  }
}
