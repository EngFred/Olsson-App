import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/utils/app_toast.dart';
import '../../bloc/sessions/sessions_bloc.dart';
import 'widgets/session_card_widget.dart';

class SessionsListScreen extends StatefulWidget {
  const SessionsListScreen({super.key});

  @override
  State<SessionsListScreen> createState() => _SessionsListScreenState();
}

class _SessionsListScreenState extends State<SessionsListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SessionsBloc>().add(LoadSessionsEvent());
  }

  void _confirmDeleteSession(BuildContext context, String sessionId, String title) {
    final theme = Theme.of(context);
    final primary = theme.primaryColor;

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: theme.scaffoldBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: primary.withAlpha(50)),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.redAccent.withAlpha(30),
              child: const Icon(LucideIcons.trash2, color: Colors.redAccent, size: 18),
            ),
            const SizedBox(width: 12),
            Text(
              'Delete Chat?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to permanently delete "$title"? This action cannot be undone.',
          style: TextStyle(
            fontSize: 14,
            color: theme.colorScheme.onSurface.withAlpha(160),
            height: 1.4,
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              'Cancel',
              style: TextStyle(color: theme.colorScheme.onSurface.withAlpha(180), fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () {
              Navigator.pop(dialogCtx);
              context.read<SessionsBloc>().add(DeleteSessionEvent(sessionId));
              AppToast.showInfo('Chat deleted');
            },
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: primary.withAlpha(30),
              child: Icon(LucideIcons.bot, color: primary, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('Olsson AI'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.palette, size: 22),
            onPressed: () => context.push('/settings'),
          ),
          IconButton(
            icon: const Icon(LucideIcons.refreshCw, size: 20),
            onPressed: () => context.read<SessionsBloc>().add(LoadSessionsEvent()),
          ),
        ],
      ),
      body: BlocConsumer<SessionsBloc, SessionsState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            AppToast.showError(state.errorMessage!);
          }
        },
        builder: (context, state) {
          if (state.isLoading && state.sessions.isEmpty) {
            return Center(child: SpinKitFadingCircle(color: primary, size: 36));
          }

          if (state.sessions.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: primary.withAlpha(20),
                    child: Icon(LucideIcons.messagesSquare, size: 40, color: primary),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No conversations yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the button below to start a new chat with Olsson.',
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.colorScheme.onSurface.withAlpha(140),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: primary,
            onRefresh: () async {
              context.read<SessionsBloc>().add(LoadSessionsEvent());
            },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: state.sessions.length,
              itemBuilder: (context, index) {
                final session = state.sessions[index];
                return SessionCardWidget(
                  session: session,
                  onTap: () async {
                    await context.push('/chat/${session.id}');
                    if (context.mounted) {
                      context.read<SessionsBloc>().add(LoadSessionsEvent());
                    }
                  },
                  onDelete: () => _confirmDeleteSession(context, session.id, session.title),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primary,
        foregroundColor: theme.colorScheme.onPrimary,
        icon: const Icon(LucideIcons.plus, size: 20),
        label: const Text('New Chat', style: TextStyle(fontWeight: FontWeight.w700)),
        onPressed: () async {
          await context.push('/chat');
          if (context.mounted) {
            context.read<SessionsBloc>().add(LoadSessionsEvent());
          }
        },
      ),
    );
  }
}
