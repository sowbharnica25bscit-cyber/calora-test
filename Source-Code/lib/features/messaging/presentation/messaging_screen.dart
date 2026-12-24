import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/theme/callora_icons.dart';
import '../../../core/theme/callora_spacing.dart';
import '../../../core/theme/callora_theme.dart';
import '../../../domain/models/message_item.dart';
import '../../../shared/widgets/callora_buttons.dart';
import '../../../shared/widgets/callora_cards.dart';
import '../../../shared/widgets/callora_inputs.dart';

/// Phase 16: Private and group community messaging with text, images,
/// read receipts, timestamps, safety policies, and message moderation.
class MessagingScreen extends StatefulWidget {
  const MessagingScreen({super.key, required this.controller});

  final AppSessionController controller;

  @override
  State<MessagingScreen> createState() => _MessagingScreenState();
}

class _MessagingScreenState extends State<MessagingScreen> {
  final _messageCtrl = TextEditingController();
  final _captionCtrl = TextEditingController();
  late String _selectedThreadId;
  bool _attachImage = false;

  @override
  void initState() {
    super.initState();
    _selectedThreadId = widget.controller.messageThreads.first.id;
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    _captionCtrl.dispose();
    super.dispose();
  }

  void _send() {
    widget.controller.sendMessage(
      threadId: _selectedThreadId,
      text: _messageCtrl.text,
      imageCaption: _attachImage
          ? (_captionCtrl.text.trim().isEmpty
              ? 'Attached photo update'
              : _captionCtrl.text)
          : '',
    );
    _messageCtrl.clear();
    _captionCtrl.clear();
    setState(() => _attachImage = false);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final colors = context.calloraColors;
        final threads = widget.controller.messageThreads;
        final activeThread = threads.firstWhere(
          (t) => t.id == _selectedThreadId,
          orElse: () => threads.first,
        );
        final threadMessages =
            widget.controller.messagesForThread(activeThread.id);
        final canModerate = widget.controller.canModerate;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Community Messaging'),
          ),
          body: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(
                  CalloraSpacing.md,
                  CalloraSpacing.sm,
                  CalloraSpacing.md,
                  0,
                ),
                child: Row(
                  children: threads.map((t) {
                    return Padding(
                      padding: const EdgeInsets.only(right: CalloraSpacing.xs),
                      child: CalloraFilterChip(
                        label: t.title,
                        icon: t.type == MessageChannelType.privateDirect
                            ? Icons.lock_outline_rounded
                            : CalloraIcons.community,
                        selected: t.id == activeThread.id,
                        onSelected: () {
                          setState(() => _selectedThreadId = t.id);
                          widget.controller.markThreadRead(t.id);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(CalloraSpacing.md),
                child: CalloraStatusBanner(
                  title:
                      '${activeThread.type == MessageChannelType.privateDirect ? "Private Direct" : "Group Thread"} • Safety Policy',
                  subtitle: activeThread.safetyNotice,
                  icon: Icons.policy_outlined,
                  tone: CalloraTone.info,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CalloraSpacing.md,
                  ),
                  itemCount: threadMessages.length,
                  itemBuilder: (context, index) {
                    final msg = threadMessages[index];
                    final isRemoved =
                        msg.moderationStatus == MessageModerationStatus.removed;
                    final isFlagged =
                        msg.moderationStatus == MessageModerationStatus.flagged;

                    return Padding(
                      padding:
                          const EdgeInsets.only(bottom: CalloraSpacing.sm),
                      child: CalloraCard(
                        accentColor: isRemoved
                            ? colors.emergency
                            : isFlagged
                                ? colors.warning
                                : msg.isFromCurrentUser
                                    ? colors.primary
                                    : null,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  msg.senderName,
                                  style: context.textTheme.titleSmall,
                                ),
                                const SizedBox(width: CalloraSpacing.xs),
                                Text(
                                  msg.timestampLabel,
                                  style: context.textTheme.bodySmall,
                                ),
                                const Spacer(),
                                if (isFlagged)
                                  const CalloraToneChip(
                                    label: 'Flagged',
                                    tone: CalloraTone.warning,
                                  ),
                                if (isRemoved)
                                  const CalloraToneChip(
                                    label: 'Removed',
                                    tone: CalloraTone.emergency,
                                  ),
                                const SizedBox(width: 4),
                                Icon(
                                  msg.isRead
                                      ? Icons.done_all_rounded
                                      : Icons.done_rounded,
                                  size: 16,
                                  color: msg.isRead
                                      ? colors.primary
                                      : colors.textMuted,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isRemoved
                                  ? '[Message removed by moderator]'
                                  : msg.text,
                              style: context.textTheme.bodyMedium?.copyWith(
                                fontStyle: isRemoved
                                    ? FontStyle.italic
                                    : FontStyle.normal,
                              ),
                            ),
                            if (!isRemoved && msg.hasImage) ...[
                              const SizedBox(height: CalloraSpacing.xs),
                              Container(
                                padding: const EdgeInsets.all(CalloraSpacing.sm),
                                decoration: BoxDecoration(
                                  color: colors.primaryContainer
                                      .withValues(alpha: 0.4),
                                  borderRadius: CalloraRadii.button,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.image_outlined,
                                      color: colors.onPrimaryContainer,
                                    ),
                                    const SizedBox(width: CalloraSpacing.xs),
                                    Expanded(
                                      child: Text(
                                        msg.imageCaption.isEmpty
                                            ? 'Attached photo'
                                            : msg.imageCaption,
                                        style: context.textTheme.labelMedium
                                            ?.copyWith(
                                          color: colors.onPrimaryContainer,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: CalloraSpacing.xs),
                            Row(
                              children: [
                                TextButton(
                                  onPressed: () =>
                                      widget.controller.moderateMessage(
                                    msg.id,
                                    MessageModerationStatus.flagged,
                                    note: 'Flagged for moderator review',
                                  ),
                                  child: const Text('Flag'),
                                ),
                                if (canModerate && !isRemoved)
                                  TextButton(
                                    onPressed: () =>
                                        widget.controller.moderateMessage(
                                      msg.id,
                                      MessageModerationStatus.removed,
                                      note: 'Moderated',
                                    ),
                                    child: const Text('Remove'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(CalloraSpacing.md),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border(top: BorderSide(color: colors.border)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_attachImage) ...[
                      CalloraTextField(
                        label: 'Image Caption',
                        hintText: 'Describe attached photo',
                        controller: _captionCtrl,
                      ),
                      const SizedBox(height: CalloraSpacing.xs),
                    ],
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Toggle image attachment',
                          icon: Icon(
                            _attachImage
                                ? Icons.image_rounded
                                : Icons.image_outlined,
                            color: _attachImage
                                ? colors.primary
                                : colors.textSecondary,
                          ),
                          onPressed: () =>
                              setState(() => _attachImage = !_attachImage),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _messageCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Write a message...',
                            ),
                            onSubmitted: (_) => _send(),
                          ),
                        ),
                        const SizedBox(width: CalloraSpacing.xs),
                        CalloraButton(
                          label: 'Send',
                          icon: Icons.send_rounded,
                          onPressed: _send,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
