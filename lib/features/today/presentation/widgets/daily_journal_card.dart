import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_radii.dart';
import '../../../../core/theme/echo_shadows.dart';
import '../../../../core/theme/echo_typography.dart';
import '../../../../core/widgets/echo_media_image.dart';
import '../../domain/entities/daily_journal_entity.dart';

class DailyJournalCard extends StatelessWidget {
  const DailyJournalCard({super.key, required this.journal});

  final DailyJournalEntity journal;

  @override
  Widget build(BuildContext context) {
    if (!journal.hasMoments) return const SizedBox.shrink();

    final dateLabel = DateFormat('EEEE, MMM d').format(DateTime.now());

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: EchoColors.canvas.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(EchoRadii.hero),
        border: Border.all(color: EchoColors.hero.withValues(alpha: 0.08)),
        boxShadow: EchoShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: EchoColors.mint.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(LucideIcons.bookOpen, color: EchoColors.hero, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Today\'s journal', style: EchoTypography.title().copyWith(fontSize: 17)),
                    Text(dateLabel, style: EchoTypography.caption(color: EchoColors.mute)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(journal.introLine, style: EchoTypography.body().copyWith(fontWeight: FontWeight.w600)),
          if (journal.topPlace != null) ...[
            const SizedBox(height: 8),
            _JournalRow(icon: LucideIcons.mapPin, label: 'Top place', value: journal.topPlace!),
          ],
          if (journal.mood != null) ...[
            const SizedBox(height: 6),
            _JournalRow(icon: LucideIcons.heart, label: 'Mood', value: journal.mood!),
          ],
          if (journal.highlights.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Highlights', style: EchoTypography.caption(color: EchoColors.mute).copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...journal.highlights.map((h) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      _HighlightThumb(highlight: h),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(h.label, style: EchoTypography.body().copyWith(fontSize: 14)),
                      ),
                    ],
                  ),
                )),
          ],
          const SizedBox(height: 6),
          Text(
            journal.closingLine,
            style: EchoTypography.caption(color: EchoColors.hero).copyWith(fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}

class _JournalRow extends StatelessWidget {
  const _JournalRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: EchoColors.mute),
        const SizedBox(width: 6),
        Text('$label: ', style: EchoTypography.caption(color: EchoColors.mute)),
        Expanded(
          child: Text(value, style: EchoTypography.body().copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}

class _HighlightThumb extends StatelessWidget {
  const _HighlightThumb({required this.highlight});

  final DailyJournalHighlightEntity highlight;

  @override
  Widget build(BuildContext context) {
    final url = highlight.mediaUrl;
    if (url != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: EchoMediaImage(url, width: 36, height: 36, fit: BoxFit.cover),
      );
    }

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: EchoColors.soft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        highlight.label.toLowerCase().contains('voice') ? LucideIcons.mic : LucideIcons.sparkles,
        size: 16,
        color: EchoColors.hero,
      ),
    );
  }
}
