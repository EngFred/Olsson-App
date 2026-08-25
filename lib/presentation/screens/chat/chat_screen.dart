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

  void _scrollToNewMessage() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        // Smoothly scroll down by a reasonable offset (180px) instead of jumping all the way to bottom
        // This ensures the top/start of long generated messages remains visible to read naturally!
        final targetOffset = (_scrollController.offset + 220).clamp(
          0.0,
          _scrollController.position.maxScrollExtent,
        );
        _scrollController.animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 350),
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
    final theme = Theme.of(context);
    final primary = theme.primaryColor;

    return BlocConsumer<ChatBloc, ChatState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          AppToast.showError(state.errorMessage!);
        }
        if (state.messages.isNotEmpty) {
          _scrollToNewMessage();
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
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(LucideIcons.arrowLeft),
              onPressed: () => context.pop(),
            ),
            title: GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  builder: (_) => ModelSelectorBottomSheet(
                    currentSelection: state.selectedModel,
                    onSelect: (ModelChoice model) {
                      context.read<ChatBloc>().add(SelectModelEvent(model));
                    },
                  ),
                );
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Olsson AI',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            state.selectedModel.title,
                            style: TextStyle(
                              fontSize: 11,
                              color: primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Icon(LucideIcons.chevronDown, size: 12, color: primary),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(LucideIcons.rotateCcw, size: 20),
                tooltip: 'Retry last response',
                onPressed: state.isLoading
                    ? null
                    : () {
                        context.read<ChatBloc>().add(RetryLastTurnEvent());
                      },
              ),
              IconButton(
                icon: const Icon(LucideIcons.palette, size: 20),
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
                  child: state.messages.isEmpty && !state.isLoading
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 36,
                                backgroundColor: primary.withAlpha(25),
                                child: Icon(LucideIcons.bot, size: 36, color: primary),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'How can I help you today, Fred?',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.onSurface.withAlpha(180),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          itemCount: state.messages.length + (state.isLoading ? 1 : 0),
                          itemBuilder: (context, index) {
                            // In-place Thinking Bubble at the exact spot where the response appears!
                            if (index == state.messages.length && state.isLoading) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    CircleAvatar(
                                      radius: 14,
                                      backgroundColor: primary.withAlpha(40),
                                      child: Icon(LucideIcons.bot, size: 16, color: primary),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                      decoration: BoxDecoration(
                                        color: theme.cardColor,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(20),
                                          topRight: Radius.circular(20),
                                          bottomLeft: Radius.circular(4),
                                          bottomRight: Radius.circular(20),
                                        ),
                                        border: Border.all(color: primary.withAlpha(30)),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SpinKitThreeBounce(color: primary, size: 16),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Olsson is thinking...',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: theme.colorScheme.onSurface.withAlpha(160),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ).animate().fadeIn(duration: 200.ms);
                            }

                            final msg = state.messages[index];
                            return MessageBubbleWidget(
                              message: msg,
                              onReply: () {
                                context.read<ChatBloc>().add(SetReplyingToEvent(msg));
                              },
                            );
                          },
                        ),
                ),

                // ── Chat Input ────────────────────────────────────────────────
                ChatInputFieldWidget(
                  isLoading: state.isLoading,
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
