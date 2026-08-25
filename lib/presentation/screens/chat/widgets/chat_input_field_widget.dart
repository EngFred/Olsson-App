import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:olsson_app/domain/entities/chat_entities.dart';

class ChatInputFieldWidget extends StatefulWidget {
  final Function(String message, String? imageData) onSend;
  final ChatMessage? replyingTo;
  final VoidCallback onCancelReply;
  final bool isLoading;

  const ChatInputFieldWidget({
    super.key,
    required this.onSend,
    this.replyingTo,
    required this.onCancelReply,
    required this.isLoading,
  });

  @override
  State<ChatInputFieldWidget> createState() => _ChatInputFieldWidgetState();
}

class _ChatInputFieldWidgetState extends State<ChatInputFieldWidget> {
  final TextEditingController _textController = TextEditingController();

  void _handleSend() {
    final text = _textController.text.trim();
    if (text.isEmpty || widget.isLoading) return;
    widget.onSend(text, null);
    _textController.clear();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.primaryColor;

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).padding.bottom + 8,
        top: 8,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(color: primary.withAlpha(25), width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Quoted Reply Banner ───────────────────────────────────────────
          if (widget.replyingTo != null)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border(left: BorderSide(color: primary, width: 3)),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.reply, size: 14, color: primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.replyingTo!.isUser ? 'Replying to yourself' : 'Replying to Olsson',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: primary,
                          ),
                        ),
                        Text(
                          widget.replyingTo!.content,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurface.withAlpha(150),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, size: 16),
                    onPressed: widget.onCancelReply,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

          // ── Text Input & Send Button ──────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: primary.withAlpha(30)),
                  ),
                  child: TextField(
                    controller: _textController,
                    minLines: 1,
                    maxLines: 5,
                    style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'Message Olsson...',
                      hintStyle: TextStyle(color: theme.colorScheme.onSurface.withAlpha(100)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                    onSubmitted: (_) => _handleSend(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: widget.isLoading ? null : _handleSend,
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: widget.isLoading ? primary.withAlpha(80) : primary,
                  child: Icon(
                    LucideIcons.send,
                    size: 18,
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
