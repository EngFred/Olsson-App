import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:olsson_app/core/utils/app_toast.dart';
import 'package:olsson_app/domain/entities/chat_entities.dart';
import 'package:olsson_app/presentation/bloc/chat/chat_bloc.dart';
import 'package:olsson_app/presentation/screens/chat/widgets/chat_input_field_widget.dart';
import 'package:olsson_app/presentation/screens/chat/widgets/identity_verification_dialog.dart';
import 'package:olsson_app/presentation/screens/chat/widgets/message_bubble_widget.dart';
import 'package:olsson_app/presentation/screens/chat/widgets/model_selector_bottom_sheet.dart';

class ChatScreen extends StatefulWidget {
  final String? sessionId;

  const ChatScreen({super.key, this.sessionId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isDialogShowing = false;

  @override
  void initState() {
    super.initState();
    if (widget.sessionId != null) {
      context.read<ChatBloc>().add(LoadChatHistoryEvent(widget.sessionId!));
    } else {
      context.read<ChatBloc>().add(StartNewChatEvent());
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _showVerificationDialog() {
    if (_isDialogShowing) return;
    _isDialogShowing = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => BlocBuilder<ChatBloc, ChatState>(
        builder: (context, state) {
          return IdentityVerificationDialog(
            isLoading: state.isLoading,
            onVerify: (answer) {
              context.read<ChatBloc>().add(VerifyIdentityEvent(answer));
            },
            onCancel: () {
              _isDialogShowing = false;
              Navigator.of(dialogContext).pop();
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
          );
        },
      ),
    ).then((_) => _isDialogShowing = false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChatBloc, ChatState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          AppToast.showError(state.errorMessage!);
        }
        if (state.messages.isNotEmpty) {
          _scrollToBottom();
        }
        // If security challenge detected and not yet verified, open verification dialog
        if (!state.isVerified &&
            state.messages.isNotEmpty &&
            state.messages.last.content.contains('Identity Verification Required')) {
          _showVerificationDialog();
        } else if (state.isVerified && _isDialogShowing) {
          _isDialogShowing = false;
          Navigator.of(context, rootNavigator: true).pop();
          AppToast.showSuccess('Identity verified! Welcome Fred.');
        }
      },
      builder: (context, state) {
        final reversedMessages = state.messages.reversed.toList();
        final hasThinkingBubble = state.isSendingMessage;
        final totalItemCount = reversedMessages.length + (hasThinkingBubble ? 1 : 0);

        return Scaffold(
          backgroundColor: const Color(0xFF0E1621), // Telegram Dark Chat Wallpaper Background

          // ── Telegram Chat Header App Bar ─────────────────────────────────
          appBar: AppBar(
            backgroundColor: const Color(0xFF17212B),
            elevation: 0.5,
            leadingWidth: 40,
            leading: IconButton(
              icon: const Icon(LucideIcons.arrowLeft, color: Colors.white),
              onPressed: () => context.pop(),
            ),
            titleSpacing: 0,
            title: GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: const Color(0xFF17212B),
                  builder: (_) => ModelSelectorBottomSheet(
                    currentSelection: state.selectedModel,
                    onSelect: (ModelChoice model) {
                      context.read<ChatBloc>().add(SelectModelEvent(model));
                    },
                  ),
                );
              },
              child: Row(
                children: [
                  // Telegram Bot/Chat Avatar
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFF3390EC),
                    child: const Icon(LucideIcons.bot, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Olsson AI',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                      Row(
                        children: [
                          Text(
                            'bot • ${state.selectedModel.title}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF767D85),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(LucideIcons.chevronDown, size: 12, color: Color(0xFF767D85)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(LucideIcons.rotateCcw, size: 20, color: Colors.white70),
                tooltip: 'Retry last response',
                onPressed: state.isLoading || state.isSendingMessage
                    ? null
                    : () {
                        context.read<ChatBloc>().add(RetryLastTurnEvent());
                      },
              ),
              IconButton(
                icon: const Icon(LucideIcons.palette, size: 20, color: Colors.white70),
                tooltip: 'Theme settings',
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),

          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusScope.of(context).unfocus(),
            child: Column(
              children: [
                // ── Messages List ─────────────────────────────────────────────
                Expanded(
                  child: state.isLoading && state.messages.isEmpty
                      ? const Center(child: SpinKitFadingCircle(color: Color(0xFF3390EC), size: 36))
                      : state.messages.isEmpty && !state.isSendingMessage
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 36,
                                    backgroundColor: const Color(0xFF3390EC).withAlpha(30),
                                    child: const Icon(LucideIcons.bot, size: 36, color: Color(0xFF3390EC)),
                                  ),
                                  const SizedBox(height: 14),
                                  const Text(
                                    'Olsson AI Assistant',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Send a message or photo to start chatting',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.white.withAlpha(120),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              reverse: true, // Standard Chat app structure (starts at bottom index 0)
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              itemCount: totalItemCount,
                              itemBuilder: (context, index) {
                                // If sending, index 0 is the Telegram-style thinking bubble
                                if (hasThinkingBubble && index == 0) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF212D3B),
                                            borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(16),
                                              topRight: Radius.circular(16),
                                              bottomLeft: Radius.circular(3),
                                              bottomRight: Radius.circular(16),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const SpinKitThreeBounce(color: Color(0xFF3390EC), size: 14),
                                              const SizedBox(width: 8),
                                              Text(
                                                'typing...',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.white.withAlpha(160),
                                                  fontStyle: FontStyle.italic,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ).animate().fadeIn(duration: 150.ms);
                                }

                                final messageIndex = hasThinkingBubble ? index - 1 : index;
                                final msg = reversedMessages[messageIndex];

                                return MessageBubbleWidget(
                                  message: msg,
                                  onReply: () {
                                    context.read<ChatBloc>().add(SetReplyingToEvent(msg));
                                  },
                                );
                              },
                            ),
                ),

                // ── Telegram Chat Input Bar ───────────────────────────────────
                ChatInputFieldWidget(
                  isLoading: state.isSendingMessage,
                  replyingTo: state.replyingToMessage,
                  onCancelReply: () {
                    context.read<ChatBloc>().add(SetReplyingToEvent(null));
                  },
                  onSend: (message, imageData) {
                    context.read<ChatBloc>().add(SendUserMessageEvent(
                      message: message,
                      imageData: imageData,
                      replyToId: state.replyingToMessage?.id,
                    ));
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
