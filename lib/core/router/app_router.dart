import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:olsson_app/presentation/screens/chat/chat_screen.dart';
import 'package:olsson_app/presentation/screens/main_navigation_shell.dart';
import 'package:olsson_app/presentation/screens/sessions/sessions_list_screen.dart';
import 'package:olsson_app/presentation/screens/settings/settings_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

class AppRouter {
  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      // ── Main Shell with Persistent Bottom Navigation (Chats + Settings) ─
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainNavigationShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const SessionsListScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),

      // ── Fullscreen Chat Routes (Pushes on top without bottom nav) ────────
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/chat',
        builder: (context, state) => const ChatScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/chat/:id',
        builder: (context, state) {
          final sessionId = state.pathParameters['id'];
          return ChatScreen(sessionId: sessionId);
        },
      ),
    ],
  );
}
