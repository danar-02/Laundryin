import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_theme.dart';

/// Representation of an in-app chat message.
class ChatMessage {
  final String text;
  final bool isSender;
  final String time;

  const ChatMessage({
    required this.text,
    required this.isSender,
    required this.time,
  });
}

/// A comprehensive In-App Live Chat bottom sheet modal.
/// Provides direct in-app messaging between Customer, Outlet CS, and Courier
/// without needing third-party redirects like WhatsApp.
class InAppChatSheet extends StatefulWidget {
  final String title;
  final String subtitle;
  final String orderId;
  final IconData avatarIcon;
  final Color avatarColor;
  final String initialMessage;
  final List<String> quickReplies;
  final String Function(String userMessage)? autoReplyGenerator;

  const InAppChatSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.orderId,
    this.avatarIcon = Icons.support_agent_rounded,
    this.avatarColor = AppColors.primary,
    required this.initialMessage,
    this.quickReplies = const [],
    this.autoReplyGenerator,
  });

  static Future<void> show({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String orderId,
    IconData avatarIcon = Icons.support_agent_rounded,
    Color avatarColor = AppColors.primary,
    required String initialMessage,
    List<String> quickReplies = const [],
    String Function(String userMessage)? autoReplyGenerator,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => InAppChatSheet(
        title: title,
        subtitle: subtitle,
        orderId: orderId,
        avatarIcon: avatarIcon,
        avatarColor: avatarColor,
        initialMessage: initialMessage,
        quickReplies: quickReplies,
        autoReplyGenerator: autoReplyGenerator,
      ),
    );
  }

  @override
  State<InAppChatSheet> createState() => _InAppChatSheetState();
}

class _InAppChatSheetState extends State<InAppChatSheet> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];

  @override
  void initState() {
    super.initState();
    _messages.add(
      ChatMessage(
        text: widget.initialMessage,
        isSender: false,
        time: _formatCurrentTime(),
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _formatCurrentTime() {
    final now = DateTime.now();
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');
    return '$h.$m WIB';
  }

  void _sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    setState(() {
      _messages.add(
        ChatMessage(
          text: trimmed,
          isSender: true,
          time: _formatCurrentTime(),
        ),
      );
    });
    _textController.clear();
    _scrollToBottom();

    if (widget.autoReplyGenerator != null) {
      final reply = widget.autoReplyGenerator!(trimmed);
      setState(() {
        _messages.add(
          ChatMessage(
            text: reply,
            isSender: false,
            time: _formatCurrentTime(),
          ),
        );
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 60,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      margin: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.sm),
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Top Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: widget.avatarColor.withValues(alpha: 0.15),
                        child: Icon(widget.avatarIcon, color: widget.avatarColor, size: 22),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                widget.title,
                                style: AppTextTheme.bodyMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: AppRadius.pillRadius,
                              ),
                              child: Text(
                                widget.orderId,
                                style: AppTextTheme.caption.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          widget.subtitle,
                          style: AppTextTheme.caption.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 22),
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Tutup Chat',
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // In-App Notice Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
              color: AppColors.surfaceVariant,
              child: Row(
                children: [
                  const Icon(Icons.verified_user_rounded, size: 14, color: AppColors.success),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Live Chat Langsung di Aplikasi Laundryin • Privasi Aman & Tanpa WA',
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Messages List
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: _messages.length,
                itemBuilder: (ctx, index) {
                  final msg = _messages[index];
                  return _buildMessageItem(msg);
                },
              ),
            ),

            // Quick suggestion chips
            if (widget.quickReplies.isNotEmpty)
              Container(
                height: 38,
                margin: const EdgeInsets.only(bottom: 6),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  itemCount: widget.quickReplies.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (ctx, idx) {
                    final qr = widget.quickReplies[idx];
                    return ActionChip(
                      label: Text(
                        qr,
                        style: const TextStyle(fontSize: 11, color: AppColors.textPrimary),
                      ),
                      backgroundColor: AppColors.surfaceVariant,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      side: BorderSide(color: AppColors.border.withValues(alpha: 0.8)),
                      onPressed: () => _sendMessage(qr),
                    );
                  },
                ),
              ),

            // Input field & Send button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: AppRadius.pillRadius,
                        border: Border.all(color: AppColors.border),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: TextField(
                        controller: _textController,
                        style: AppTextTheme.bodyMedium,
                        decoration: InputDecoration(
                          hintText: 'Ketik pesan di sini...',
                          hintStyle: AppTextTheme.bodyMedium.copyWith(color: AppColors.textMuted),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        onSubmitted: _sendMessage,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary,
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, size: 18, color: Colors.white),
                      onPressed: () => _sendMessage(_textController.text),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageItem(ChatMessage msg) {
    if (msg.isSender) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              msg.time,
              style: AppTextTheme.caption.copyWith(color: AppColors.textMuted, fontSize: 10),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.done_all_rounded, size: 12, color: AppColors.primary),
            const SizedBox(width: 6),
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(4),
                  ),
                ),
                child: Text(
                  msg.text,
                  style: AppTextTheme.bodyMedium.copyWith(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: widget.avatarColor.withValues(alpha: 0.15),
              child: Icon(widget.avatarIcon, color: widget.avatarColor, size: 14),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      border: Border.all(color: AppColors.border),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        topRight: Radius.circular(16),
                        bottomLeft: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                    ),
                    child: Text(
                      msg.text,
                      style: AppTextTheme.bodyMedium.copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    msg.time,
                    style: AppTextTheme.caption.copyWith(color: AppColors.textMuted, fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }
}
