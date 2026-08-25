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
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<SessionsBloc>().add(LoadSessionsEvent());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _confirmDeleteSession(BuildContext context, String sessionId, String title) {
    final theme = Theme.of(context);
    final primary = theme.primaryColor;

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF1C242F),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: primary.withAlpha(50)),
        ),
        title: const Text(
          'Delete Chat',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "$title"?',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withAlpha(180),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF3390EC), fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              context.read<SessionsBloc>().add(DeleteSessionEvent(sessionId));
              AppToast.showInfo('Chat deleted');
            },
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w700)),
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
      // ── Telegram-Style Top App Bar ─────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leadingWidth: 54,
        leading: Padding(
          padding: const EdgeInsets.only(left: 14),
          child: Center(
            child: CircleAvatar(
              radius: 18,
              backgroundColor: primary.withAlpha(40),
              child: Icon(LucideIcons.bot, color: primary, size: 20),
            ),
          ),
        ),
        title: const Text(
          'Olsson AI',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.palette, size: 22),
            tooltip: 'Theme settings',
            onPressed: () => context.push('/settings'),
          ),
          IconButton(
            icon: const Icon(LucideIcons.refreshCw, size: 20),
            tooltip: 'Refresh',
            onPressed: () => context.read<SessionsBloc>().add(LoadSessionsEvent()),
          ),
        ],
      ),

      body: Column(
        children: [
          // ── Telegram Search Bar ───────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF1E2836).withAlpha(160),
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
                style: const TextStyle(fontSize: 14, color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search chats',
                  hintStyle: TextStyle(fontSize: 14, color: Colors.white.withAlpha(100)),
                  prefixIcon: Icon(LucideIcons.search, size: 18, color: Colors.white.withAlpha(120)),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(LucideIcons.x, size: 16, color: Colors.white60),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),

          // ── Chat List ─────────────────────────────────────────────────────
          Expanded(
            child: BlocConsumer<SessionsBloc, SessionsState>(
              listener: (context, state) {
                if (state.errorMessage != null) {
                  AppToast.showError(state.errorMessage!);
                }
              },
              builder: (context, state) {
                if (state.isLoading && state.sessions.isEmpty) {
                  return Center(child: SpinKitFadingCircle(color: primary, size: 36));
                }

                final filteredSessions = state.sessions.where((s) {
                  if (_searchQuery.isEmpty) return true;
                  return s.title.toLowerCase().contains(_searchQuery);
                }).toList();

                if (filteredSessions.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: primary.withAlpha(20),
                          child: Icon(LucideIcons.messagesSquare, size: 36, color: primary),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          _searchQuery.isEmpty ? 'No conversations yet' : 'No results found',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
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
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: filteredSessions.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 1,
                      indent: 74,
                      endIndent: 0,
                      color: Colors.white.withAlpha(12),
                    ),
                    itemBuilder: (context, index) {
                      final session = filteredSessions[index];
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
          ),
        ],
      ),

      // ── Telegram Floating Action Button ────────────────────────────────────
      floatingActionButton: FloatingActionButton(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const CircleBorder(),
        onPressed: () async {
          await context.push('/chat');
          if (context.mounted) {
            context.read<SessionsBloc>().add(LoadSessionsEvent());
          }
        },
        child: const Icon(LucideIcons.messageSquarePlus, size: 24),
      ),
    );
  }
}
