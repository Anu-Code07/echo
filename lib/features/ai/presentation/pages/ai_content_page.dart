import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_spacing.dart';
import '../../../../core/widgets/echo_card.dart';
import '../../../../core/widgets/echo_text.dart';
import '../../data/repositories/ai_repository_impl.dart';
import '../../domain/entities/ai_content_entity.dart';

class AiContentPage extends StatefulWidget {
  const AiContentPage({super.key, required this.jobType, required this.pageTitle});

  final String jobType;
  final String pageTitle;

  @override
  State<AiContentPage> createState() => _AiContentPageState();
}

class _AiContentPageState extends State<AiContentPage> {
  AiContentEntity? _content;
  var _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = context.read<AiRepositoryImpl>();
      final content = await repo.getOrGenerate(widget.jobType);
      if (mounted) setState(() => _content = content);
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not load content. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EchoColors.soft,
      appBar: AppBar(
        title: Text(widget.pageTitle),
        backgroundColor: EchoColors.canvas,
        foregroundColor: EchoColors.ink,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: EchoColors.hero))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(EchoSpacing.screenH),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        EchoText(_error!, variant: EchoTextVariant.body, color: EchoColors.ink),
                        const SizedBox(height: EchoSpacing.md),
                        TextButton(onPressed: _load, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(EchoSpacing.screenH),
                  child: EchoCard(
                    tone: EchoTone.hero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EchoText(
                          _content?.title ?? widget.pageTitle,
                          variant: EchoTextVariant.title,
                          color: EchoColors.canvas,
                        ),
                        if (_content != null) ...[
                          const SizedBox(height: EchoSpacing.xs),
                          EchoText(
                            DateFormat.yMMMd().format(_content!.createdAt),
                            variant: EchoTextVariant.caption,
                            color: EchoColors.canvas.withValues(alpha: 0.7),
                          ),
                        ],
                        const SizedBox(height: EchoSpacing.lg),
                        EchoText(
                          _content?.body ?? '',
                          variant: EchoTextVariant.body,
                          color: EchoColors.canvas.withValues(alpha: 0.9),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
