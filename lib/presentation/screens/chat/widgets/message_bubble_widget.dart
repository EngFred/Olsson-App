import 'dart:convert';
import 'package:flutter/material.dart';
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

    // Dynamically derived from the selected Theme:
    final outgoingBubbleColor = theme.colorScheme.primaryContainer;
    final incomingBubbleColor = theme.colorScheme.surfaceContainerHighest;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // ── Quoted Reply Banner (Telegram Style) ───────────────────────────
          if (message.replyToContent != null)
            Container(
              margin: EdgeInsets.only(
                bottom: 2,
                left: isUser ? 48 : 0,
                right: isUser ? 0 : 48,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isUser ? outgoingBubbleColor.withAlpha(180) : incomingBubbleColor.withAlpha(180),
                borderRadius: BorderRadius.circular(8),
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
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // ── Telegram Dynamic Bubble Container (Shrink-wraps to fit message length naturally) ─
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.82,
                  ),
                  decoration: BoxDecoration(
                    color: isUser ? outgoingBubbleColor : incomingBubbleColor,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: isUser ? const Radius.circular(16) : const Radius.circular(3),
                      bottomRight: isUser ? const Radius.circular(3) : const Radius.circular(16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(20),
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: isUser ? const Radius.circular(16) : const Radius.circular(3),
                      bottomRight: isUser ? const Radius.circular(3) : const Radius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Telegram Edge-to-Edge Image Header
                        if (message.imageUrl != null && message.imageUrl!.isNotEmpty)
                          GestureDetector(
                            onTap: () => _showFullScreenImage(context, message.imageUrl!),
                            child: Hero(
                              tag: message.id,
                              child: Container(
                                constraints: const BoxConstraints(maxHeight: 280),
                                width: double.infinity,
                                child: Image.memory(
                                  base64Decode(message.imageUrl!),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),

                        // Message Text Body + Embedded Telegram Inline Timestamp
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Responded-by Badge (Telegram Channel / Bot Tag)
                              if (!isUser && message.respondedBy != null) ...[
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      message.respondedBy!,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: primary,
                                        letterSpacing: 0.1,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                              ],

                              // Text + Inline Timestamp (Intrinsic Sizing)
                              Wrap(
                                alignment: WrapAlignment.end,
                                crossAxisAlignment: WrapCrossAlignment.end,
                                spacing: 8,
                                runSpacing: 2,
                                children: [
                                  if (isUser)
                                    Text(
                                      message.content,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w400,
                                        height: 1.3,
                                      ),
                                    )
                                  else
                                    MarkdownBody(
                                      data: message.content,
                                      selectable: true,
                                      styleSheet: MarkdownStyleSheet(
                                        p: const TextStyle(
                                          fontSize: 15,
                                          color: Colors.white,
                                          height: 1.35,
                                        ),
                                        code: TextStyle(
                                          backgroundColor: theme.scaffoldBackgroundColor,
                                          color: primary,
                                          fontFamily: 'monospace',
                                          fontSize: 13,
                                        ),
                                        codeblockDecoration: BoxDecoration(
                                          color: theme.scaffoldBackgroundColor,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        tableBorder: TableBorder.all(
                                          color: Colors.white24,
                                          borderRadius: BorderRadius.circular(6),
                                          width: 1,
                                        ),
                                        tableHead: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: primary,
                                        ),
                                        tableCellsPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                      ),
                                    ),

                                  // Timestamp & Double Checks inline with text
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        DateFormat('h:mm a').format(message.createdAt),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.white.withAlpha(140),
                                        ),
                                      ),
                                      if (isUser) ...[
                                        const SizedBox(width: 3),
                                        Icon(
                                          LucideIcons.checkCheck,
                                          size: 13,
                                          color: primary.withAlpha(200),
                                        ),
                                      ],
                                    ],
                                  ),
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
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(LucideIcons.reply, size: 14, color: Colors.white38),
                  onPressed: onReply,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Reply',
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
