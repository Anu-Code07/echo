import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/motion/echo_motion.dart';
import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_spacing.dart';
import '../../../../core/widgets/echo_brand_name.dart';
import '../../../../core/widgets/echo_card.dart';
import '../../../../core/widgets/echo_text.dart';
import '../../domain/entities/album_entity.dart';
import '../../domain/entities/memory_entity.dart';
import '../bloc/memory_bloc.dart';

class MemoriesPage extends StatefulWidget {
  const MemoriesPage({super.key});

  @override
  State<MemoriesPage> createState() => _MemoriesPageState();
}

class _MemoriesPageState extends State<MemoriesPage> {
  @override
  void initState() {
    super.initState();
    context.read<MemoryBloc>().add(const MemoryLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EchoColors.soft,
      body: SafeArea(
        child: BlocBuilder<MemoryBloc, MemoryState>(
          builder: (context, state) {
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(EchoSpacing.screenH),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EchoBrandName(size: BrandNameSize.compact).animate().fadeIn().slideX(begin: -0.1, end: 0),
                        const SizedBox(height: EchoSpacing.xs),
                        const EchoText('Memories', variant: EchoTextVariant.display),
                        const EchoText('Your life, grouped into chapters.', variant: EchoTextVariant.body),
                      ],
                    ),
                  ),
                ),
                if (state is MemoryLoading)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(EchoSpacing.xl),
                      child: Center(child: CircularProgressIndicator(color: EchoColors.hero)),
                    ),
                  )
                else if (state is MemoryFailure)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(EchoSpacing.screenH),
                      child: EchoCard(tone: EchoTone.pink, child: EchoText(state.message, variant: EchoTextVariant.body)),
                    ),
                  )
                else if (state is MemoryEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(EchoSpacing.screenH),
                      child: EchoCard(
                        tone: EchoTone.mint,
                        child: EchoText('No memories yet. Posts become memories after 24 hours.', variant: EchoTextVariant.body),
                      ),
                    ),
                  )
                else if (state is MemoryLoaded)
                  _buildContent(state.albums, state.memories)
                else
                  const SliverToBoxAdapter(child: SizedBox.shrink()),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(List<AlbumEntity> albums, List<MemoryEntity> memories) {
    if (albums.isNotEmpty) {
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, 0, EchoSpacing.screenH, 120),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final album = albums[index];
              final tone = [EchoTone.yellow, EchoTone.mint, EchoTone.pink, EchoTone.blue][index % 4];
              return AnimationConfiguration.staggeredList(
                position: index,
                child: SlideAnimation(
                  verticalOffset: 20,
                  child: FadeInAnimation(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: EchoSpacing.md),
                      child: EchoCard(
                        tone: tone,
                        child: Row(
                          children: [
                            Icon(LucideIcons.calendarRange, color: EchoColors.ink),
                            const SizedBox(width: EchoSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  EchoText(album.title, variant: EchoTextVariant.title),
                                  EchoText('${album.memoryCount} memories', variant: EchoTextVariant.caption),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
            childCount: albums.length,
          ),
        ),
      );
    }

    if (memories.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(EchoSpacing.screenH),
          child: EchoCard(
            tone: EchoTone.mint,
            child: EchoText('No memories yet. Posts become memories after 24 hours.', variant: EchoTextVariant.body),
          ),
        ),
      );
    }

    final grouped = <String, List<MemoryEntity>>{};
    for (final m in memories) {
      final key = DateFormat('MMMM yyyy').format(m.createdAt);
      grouped.putIfAbsent(key, () => []).add(m);
    }

    final sections = grouped.entries.toList();
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, 0, EchoSpacing.screenH, 120),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final section = sections[index];
            final tone = [EchoTone.yellow, EchoTone.mint, EchoTone.pink, EchoTone.blue][index % 4];
            return Padding(
              padding: const EdgeInsets.only(bottom: EchoSpacing.md),
              child: EchoCard(
                tone: tone,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EchoText(section.key, variant: EchoTextVariant.title),
                    const SizedBox(height: EchoSpacing.sm),
                    ...section.value.take(5).map(
                          (m) => Padding(
                            padding: const EdgeInsets.only(bottom: EchoSpacing.xs),
                            child: EchoText(
                              m.caption.isNotEmpty ? m.caption : (m.locationName ?? 'Memory'),
                              variant: EchoTextVariant.body,
                            ),
                          ),
                        ),
                    if (section.value.length > 5)
                      EchoText('+${section.value.length - 5} more', variant: EchoTextVariant.caption, color: EchoColors.mute),
                  ],
                ),
              ),
            );
          },
          childCount: sections.length,
        ),
      ),
    );
  }
}
