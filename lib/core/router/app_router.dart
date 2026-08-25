import 'package:go_router/go_router.dart';
import 'package:olsson_app/presentation/screens/chat/chat_screen.dart';
import 'package:olsson_app/presentation/screens/sessions/sessions_list_screen.dart';
import 'package:olsson_app/presentation/screens/settings/settings_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SessionsListScreen(),
      ),
      GoRoute(
        path: '/chat',
        builder: (context, state) => const ChatScreen(),
      ),
      GoRoute(
        path: '/chat/:id',
        builder: (context, state) {
          final sessionId = state.pathParameters['id'];
          return ChatScreen(sessionId: sessionId);
        },
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
