import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_spacing.dart';
import '../../../../core/widgets/echo_button.dart';
import '../../../../core/widgets/echo_text.dart';
import '../../data/repositories/comment_repository_impl.dart';
import '../../domain/entities/comment_entity.dart';
import '../../domain/repositories/comment_repository.dart';

class PostCommentsSheet extends StatefulWidget {
  const PostCommentsSheet({super.key, required this.postId, required this.postCaption});

  final String postId;
  final String postCaption;

  static Future<void> show(BuildContext context, {required String postId, required String postCaption}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: EchoColors.canvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => PostCommentsSheet(postId: postId, postCaption: postCaption),
    );
  }

  @override
  State<PostCommentsSheet> createState() => _PostCommentsSheetState();
}

class _PostCommentsSheetState extends State<PostCommentsSheet> {
  final _controller = TextEditingController();
  late final CommentRepository _comments = context.read<CommentRepositoryImpl>();
  List<CommentEntity> _commentsList = [];
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await _comments.getComments(widget.postId);
      if (mounted) setState(() => _commentsList = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submit() async {
    final body = _controller.text.trim();
    if (body.isEmpty) return;
    await _comments.addComment(postId: widget.postId, body: body);
    _controller.clear();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(EchoSpacing.screenH, EchoSpacing.lg, EchoSpacing.screenH, bottom + EchoSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const EchoText('Comments', variant: EchoTextVariant.title),
          if (widget.postCaption.isNotEmpty) ...[
            const SizedBox(height: EchoSpacing.xs),
            EchoText(widget.postCaption, variant: EchoTextVariant.caption, color: EchoColors.mute, maxLines: 2),
          ],
          const SizedBox(height: EchoSpacing.md),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(EchoSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_commentsList.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: EchoSpacing.lg),
              child: EchoText('No comments yet. Start the conversation.', variant: EchoTextVariant.body, color: EchoColors.mute),
            )
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.35),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _commentsList.length,
                separatorBuilder: (_, __) => const SizedBox(height: EchoSpacing.sm),
                itemBuilder: (context, i) {
                  final c = _commentsList[i];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EchoText(c.authorName, variant: EchoTextVariant.caption),
                      EchoText(c.body, variant: EchoTextVariant.body),
                    ],
                  );
                },
              ),
            ),
          const SizedBox(height: EchoSpacing.md),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(hintText: 'Add a comment…'),
                  onSubmitted: (_) => _submit(),
                ),
              ),
              const SizedBox(width: EchoSpacing.sm),
              EchoButton(label: 'Send', expanded: false, onPressed: _submit),
            ],
          ),
        ],
      ),
    );
  }
}
