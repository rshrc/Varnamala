// Flutter imports:
import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';

// Package imports:
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:words625/core/language_info.dart';
import 'package:words625/views/widgets/maya.dart';
import 'package:words625/views/widgets/scene_panel.dart';

// Project imports:
import 'package:words625/core/responsive.dart';
import 'package:words625/application/community_provider.dart';
import 'package:words625/application/identity_provider.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/domain/community/comment.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/beta_badge.dart';
import 'package:words625/views/widgets/identicon.dart';

/// Opens a course's discussion. Starts at two-thirds height and can be dragged
/// to fill the screen, because reading a long thread should not mean squinting
/// at a letterbox.
Future<void> showCommunitySheet(
  BuildContext context, {
  required TargetLanguage language,
  required String courseName,
  String? courseId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    constraints: kSheetConstraints,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DraggableScrollableSheet(
        initialChildSize: MediaQuery.viewInsetsOf(context).bottom > 0
            ? .96
            : .68,
        minChildSize: MediaQuery.viewInsetsOf(context).bottom > 0 ? .96 : .4,
        maxChildSize: 0.96,
        expand: false,
        builder: (context, scrollController) => _CommunitySheet(
          language: language,
          courseName: courseName,
          courseId: courseId,
          scrollController: scrollController,
        ),
      ),
    ),
  );
}

class _CommunitySheet extends StatefulWidget {
  const _CommunitySheet({
    required this.language,
    required this.courseName,
    required this.courseId,
    required this.scrollController,
  });

  final TargetLanguage language;
  final String courseName;
  final String? courseId;
  final ScrollController scrollController;

  @override
  State<_CommunitySheet> createState() => _CommunitySheetState();
}

class _CommunitySheetState extends State<_CommunitySheet> {
  final TextEditingController _composer = TextEditingController();
  final _focus = FocusNode();
  late Stream<List<CommunityComment>> _comments;
  late final String _thread = CommunityProvider.threadId(
    widget.language,
    widget.courseName,
  );

  CommunityComment? _replyingTo;
  String? _lastSuggestion;
  bool _posting = false;

  @override
  void initState() {
    super.initState();
    _comments = context.read<CommunityProvider>().watch(_thread);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CommunityProvider>().loadMyVotes(_thread);
    });
  }

  @override
  void dispose() {
    _composer.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _start(String prompt) {
    if (_composer.text.trim().isEmpty || _composer.text == _lastSuggestion) {
      _lastSuggestion = prompt;
      _composer.value = TextEditingValue(
        text: prompt,
        selection: TextSelection.collapsed(offset: prompt.length),
      );
    }
    _focus.requestFocus();
  }

  void _reply(CommunityComment comment) {
    setState(() => _replyingTo = comment);
    _focus.requestFocus();
  }

  Future<void> _post() async {
    if (_posting) return;
    final identity = context.read<IdentityProvider>();
    final community = context.read<CommunityProvider>();
    final text = _composer.text;
    if (text.trim().isEmpty) return;

    setState(() => _posting = true);
    final problem = await community.post(
      thread: _thread,
      text: text,
      handle: identity.handle ?? 'Learner',
      avatarSeed: identity.avatarSeed ?? identity.handle ?? 'learner',
      parentId: _replyingTo?.id,
    );
    if (!mounted) return;
    setState(() {
      _posting = false;
      if (problem == null) {
        _lastSuggestion = null;
        _composer.clear();
        _replyingTo = null;
      }
    });
    if (problem != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(problem)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.appSurface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            _Grabber(courseName: widget.courseName, language: widget.language),
            Expanded(
              child: StreamBuilder<List<CommunityComment>>(
                stream: _comments,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return ListView(
                      controller: widget.scrollController,
                      children: [
                        const Text(
                          'Couldn’t load this discussion.',
                          textAlign: TextAlign.center,
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            _comments = context.read<CommunityProvider>().watch(
                              _thread,
                            );
                          }),
                          child: const Text('Try again'),
                        ),
                      ],
                    );
                  }
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: context.appAccent,
                        strokeWidth: 3,
                      ),
                    );
                  }
                  final all = snapshot.data ?? const <CommunityComment>[];
                  if (all.isEmpty) {
                    return _EmptyThread(
                      controller: widget.scrollController,
                      courseId: widget.courseId,
                      onStart: _start,
                    );
                  }

                  // Top-level comments ranked by score; replies stay in the order
                  // they were written so a conversation still reads top to bottom.
                  final roots = all.where((c) => !c.isReply).toList()
                    ..sort((a, b) => b.score.compareTo(a.score));
                  final repliesFor = <String, List<CommunityComment>>{};
                  for (final comment in all.where((c) => c.isReply)) {
                    repliesFor
                        .putIfAbsent(comment.parentId!, () => [])
                        .add(comment);
                  }

                  return ListView.builder(
                    controller: widget.scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    itemCount: roots.length,
                    itemBuilder: (context, index) {
                      final root = roots[index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _CommentTile(
                            comment: root,
                            thread: _thread,
                            onReply: () => _reply(root),
                          ),
                          for (final reply in repliesFor[root.id] ?? const [])
                            Padding(
                              padding: const EdgeInsets.only(left: 34),
                              child: _CommentTile(
                                comment: reply,
                                thread: _thread,
                                onReply: () => _reply(root),
                              ),
                            ),
                          const SizedBox(height: 6),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
            _Composer(
              focus: _focus,
              controller: _composer,
              replyingTo: _replyingTo,
              isPosting: _posting,
              onCancelReply: () => setState(() => _replyingTo = null),
              onSubmit: _post,
            ),
          ],
        ),
      ),
    );
  }
}

class _Grabber extends StatelessWidget {
  const _Grabber({required this.courseName, required this.language});
  final String courseName;
  final TargetLanguage language;

  @override
  Widget build(BuildContext context) {
    final info = languageInfo(language);
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Container(
          width: 40,
          height: 4,
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: context.appBorder,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 8, 8),
          child: Row(
            children: [
              SvgPicture.asset(
                info.emblem,
                width: 42,
                height: 42,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${info.englishName} discussion',
                      style: text.labelMedium?.copyWith(
                        color: context.appTextSecondary,
                      ),
                    ),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            courseName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleLarge,
                          ),
                        ),
                        const SizedBox(width: 7),
                        const BetaBadge(compact: true),
                      ],
                    ),
                  ],
                ),
              ),
              const CloseButton(),
            ],
          ),
        ),
      ],
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.thread,
    required this.onReply,
  });

  final CommunityComment comment;
  final String thread;
  final VoidCallback onReply;

  @override
  Widget build(BuildContext context) {
    final community = context.watch<CommunityProvider>();
    final myVote = community.myVotes[comment.id] ?? 0;
    final isMine = comment.authorId == community.currentUserId;

    if (comment.isDeleted) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          'Comment deleted',
          style: TextStyle(
            color: context.appTextSecondary,
            fontStyle: FontStyle.italic,
            fontSize: 13,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Identicon(seed: comment.avatarSeed, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        comment.handle,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    if (isMine) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'you',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(
                              context,
                            ).colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  comment.text,
                  style: const TextStyle(fontSize: 14.5, height: 1.4),
                ),
                const SizedBox(height: 4),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _VoteButton(
                      icon: Icons.keyboard_arrow_up_rounded,
                      active: myVote == 1,
                      onTap: () => community.vote(thread, comment.id, 1),
                    ),
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${comment.score}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: myVote == 1
                              ? context.appSuccess
                              : myVote == -1
                              ? context.appDanger
                              : context.appTextSecondary,
                        ),
                      ),
                    ),
                    _VoteButton(
                      icon: Icons.keyboard_arrow_down_rounded,
                      active: myVote == -1,
                      onTap: () => community.vote(thread, comment.id, -1),
                    ),
                    const SizedBox(width: 8),
                    _LinkButton(label: 'Reply', onTap: onReply),
                    if (isMine) ...[
                      const SizedBox(width: 12),
                      _LinkButton(
                        label: 'Delete',
                        colour: context.appDanger,
                        onTap: () => community.deleteOwn(thread, comment),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VoteButton extends StatelessWidget {
  const _VoteButton({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 20,
      child: Icon(
        icon,
        size: 24,
        color: active ? context.appAccent : context.appTextSecondary,
      ),
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({required this.label, required this.onTap, this.colour});

  final String label;
  final VoidCallback onTap;
  final Color? colour;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: colour ?? context.appTextSecondary,
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.focus,
    required this.controller,
    required this.replyingTo,
    required this.isPosting,
    required this.onCancelReply,
    required this.onSubmit,
  });

  final FocusNode focus;
  final TextEditingController controller;
  final CommunityComment? replyingTo;
  final bool isPosting;
  final VoidCallback onCancelReply;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.appBorder)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (replyingTo != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Replying to ${replyingTo!.handle}',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.appTextSecondary,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: onCancelReply,
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: context.appDanger,
                    ),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  focusNode: focus,
                  readOnly: isPosting,
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 600,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: replyingTo == null
                        ? 'Write a comment…'
                        : 'Write a reply…',
                    filled: true,
                    fillColor: context.appTint(context.appAccent, .07),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    counterText: '',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) => IconButton.filled(
                  tooltip: 'Post comment',
                  onPressed: isPosting || value.text.trim().isEmpty
                      ? null
                      : onSubmit,
                  icon: isPosting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.arrow_upward_rounded),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyThread extends StatelessWidget {
  const _EmptyThread({
    required this.controller,
    required this.courseId,
    required this.onStart,
  });
  final ScrollController controller;
  final String? courseId;
  final ValueChanged<String> onStart;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final prompts = switch (courseId) {
      'greetings' => [
        'How would you greet a close friend?',
        'What’s a polite way to greet an elder?',
        'How do you say goodbye casually?',
      ],
      'food' => [
        'How do I ask for something less spicy?',
        'What would you say when ordering tea?',
        'How do I ask for the bill?',
      ],
      'travel' => [
        'How do I ask for directions?',
        'How would you ask about the fare?',
        'How do I ask where to get off?',
      ],
      'introductions' => [
        'How do you introduce a friend?',
        'How do I ask someone’s name politely?',
        'How do you say where you’re from?',
      ],
      _ => [
        'Which phrase do you use most often?',
        'What helped you remember these words?',
        'Can you share an everyday example?',
      ],
    };
    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        ScenePanel(
          art: const Maya('wave', size: 72),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Start the conversation', style: text.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Ask a question or share a tip with other learners.',
                style: text.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text('Try a question', style: text.titleSmall),
        const SizedBox(height: 4),
        for (final (index, prompt) in prompts.indexed)
          Card(
            margin: const EdgeInsets.symmetric(vertical: 5),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              horizontalTitleGap: 10,
              minLeadingWidth: 0,
              leading: Icon(
                switch (index) {
                  0 => Icons.chat_bubble_outline_rounded,
                  1 => Icons.lightbulb_outline_rounded,
                  _ => Icons.forum_outlined,
                },
                color: switch (index) {
                  0 => context.appAccent,
                  1 => context.appViolet,
                  _ => context.appSuccess,
                },
                size: 21,
              ),
              title: Text(
                prompt,
                style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              trailing: Icon(
                Icons.south_east_rounded,
                size: 18,
                color: context.appTextSecondary,
              ),
              onTap: () => onStart(prompt),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Reporting a mistake
// ---------------------------------------------------------------------------

Future<void> showReportSheet(
  BuildContext context, {
  required TargetLanguage language,
  required String courseName,
  String? commentId,
  String? sentence,
}) {
  return showModalBottomSheet<void>(
    context: context,
    constraints: kSheetConstraints,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ReportSheet(
      language: language,
      courseName: courseName,
      commentId: commentId,
      sentence: sentence,
    ),
  );
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({
    required this.language,
    required this.courseName,
    this.commentId,
    this.sentence,
  });

  final TargetLanguage language;
  final String courseName;
  final String? commentId;

  /// The line the learner was looking at when they hit report.
  final String? sentence;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  ReportReason _reason = ReportReason.wrongTranslation;
  final TextEditingController _detail = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final problem = await context.read<CommunityProvider>().reportContent(
      language: widget.language,
      courseName: widget.courseName,
      reason: _reason,
      detail: _detail.text,
      commentId: widget.commentId,
      sentence: widget.sentence,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    await context.router.maybePop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(problem ?? 'Thanks — someone will take a look.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        decoration: BoxDecoration(
          color: context.appSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Report a mistake',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'In ${widget.courseName}. This goes straight to whoever maintains '
              'the course — it is not posted publicly.',
              style: TextStyle(
                fontSize: 12.5,
                color: context.appTextSecondary,
                height: 1.4,
              ),
            ),
            if (widget.sentence != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.appInfo.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.sentence!,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            for (final reason in ReportReason.values)
              RadioListTile<ReportReason>(
                value: reason,
                groupValue: _reason,
                onChanged: (value) => setState(() => _reason = value!),
                title: Text(reason.label, style: const TextStyle(fontSize: 14)),
                contentPadding: EdgeInsets.zero,
                dense: true,
                activeColor: context.appAccent,
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _detail,
              minLines: 2,
              maxLines: 4,
              maxLength: 400,
              decoration: InputDecoration(
                hintText: 'Which sentence, and what should it say?',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _sending ? null : _send,
              style: FilledButton.styleFrom(
                backgroundColor: context.appAccent,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(_sending ? 'Sending...' : 'Send report'),
            ),
          ],
        ),
      ),
    );
  }
}
