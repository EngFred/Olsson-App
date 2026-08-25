import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:olsson_app/domain/entities/chat_entities.dart';

class MessageBubbleWidget extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onReply;
  final VoidCallback? onRetry;

  const MessageBubbleWidget({
    super.key,
    required this.message,
    this.onReply,
    this.onRetry,
  });

  void _showFullScreenImage(BuildContext context, String base64Image) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
          ),
          body: Center(
            child: InteractiveViewer(
              panEnabled: true,
              boundaryMargin: const EdgeInsets.all(20),
              minScale: 0.5,
              maxScale: 4.0,
              child: Image.memory(base64Decode(base64Image)),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final theme = Theme.of(context);
    final primary = theme.primaryColor;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // ── Quoted Parent Reply (if exists) ──────────────────────────────
          if (message.replyToContent != null)
            Container(
              margin: EdgeInsets.only(
                bottom: 4,
                left: isUser ? 48 : 0,
                right: isUser ? 0 : 48,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withAlpha(180),
                borderRadius: BorderRadius.circular(10),
                border: Border(
                  left: BorderSide(
                    color: primary,
                    width: 3,
                  ),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.reply, size: 12, color: primary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      message.replyToContent!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurface.withAlpha(160),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // ── Main Bubble Container ─────────────────────────────────────────
          Row(
            mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isUser) ...[
                CircleAvatar(
                  radius: 14,
                  backgroundColor: primary.withAlpha(40),
                  child: Icon(LucideIcons.bot, size: 16, color: primary),
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.82,
                  ),
                  decoration: BoxDecoration(
                    color: isUser ? primary : theme.cardColor,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: isUser ? const Radius.circular(20) : const Radius.circular(4),
                      bottomRight: isUser ? const Radius.circular(4) : const Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: isUser ? const Radius.circular(20) : const Radius.circular(4),
                      bottomRight: isUser ? const Radius.circular(4) : const Radius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Telegram/WhatsApp Style Edge-to-Edge Image Header
                        if (message.imageUrl != null && message.imageUrl!.isNotEmpty)
                          GestureDetector(
                            onTap: () => _showFullScreenImage(context, message.imageUrl!),
                            child: Hero(
                              tag: message.id,
                              child: Container(
                                constraints: const BoxConstraints(maxHeight: 260),
                                width: double.infinity,
                                child: Image.memory(
                                  base64Decode(message.imageUrl!),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),

                        // Message Text Body
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Assistant Responded-by Badge
                              if (!isUser && message.respondedBy != null) ...[
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: primary.withAlpha(30),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: primary.withAlpha(80), width: 0.8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(LucideIcons.sparkles, size: 11, color: primary),
                                          const SizedBox(width: 4),
                                          Text(
                                            message.respondedBy!,
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: primary,
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                              ],

                              if (isUser)
                                Text(
                                  message.content,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: theme.colorScheme.onPrimary,
                                    fontWeight: FontWeight.w400,
                                    height: 1.35,
                                  ),
                                )
                              else
                                MarkdownBody(
                                  data: message.content,
                                  selectable: true,
                                  styleSheet: MarkdownStyleSheet(
                                    p: TextStyle(
                                      fontSize: 15,
                                      color: theme.colorScheme.onSurface,
                                      height: 1.4,
                                    ),
                                    code: TextStyle(
                                      backgroundColor: theme.scaffoldBackgroundColor,
                                      color: primary,
                                      fontFamily: 'monospace',
                                      fontSize: 13,
                                    ),
                                    codeblockDecoration: BoxDecoration(
                                      color: theme.scaffoldBackgroundColor,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: primary.withAlpha(30)),
                                    ),
                                    tableBorder: TableBorder.all(
                                      color: primary.withAlpha(60),
                                      borderRadius: BorderRadius.circular(8),
                                      width: 1,
                                    ),
                                    tableHead: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: primary,
                                    ),
                                    tableCellsPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  ),
                                ),

                              const SizedBox(height: 4),

                              // Timestamp & Status
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    DateFormat('HH:mm').format(message.createdAt),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: isUser
                                          ? theme.colorScheme.onPrimary.withAlpha(180)
                                          : theme.colorScheme.onSurface.withAlpha(120),
                                    ),
                                  ),
                                  if (isUser) ...[
                                    const SizedBox(width: 4),
                                    Icon(
                                      LucideIcons.checkCheck,
                                      size: 13,
                                      color: theme.colorScheme.onPrimary.withAlpha(200),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (isUser) ...[
                const SizedBox(width: 6),
                IconButton(
                  icon: Icon(LucideIcons.reply, size: 14, color: theme.colorScheme.onSurface.withAlpha(100)),
                  onPressed: onReply,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Reply quote',
                ),
              ],
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 200.ms).slideY(begin: 0.04, end: 0);
  }
}
