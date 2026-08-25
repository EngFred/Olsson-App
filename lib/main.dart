import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/di/injection_container.dart' as di;
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'domain/usecases/chat_usecases.dart';
import 'presentation/bloc/chat/chat_bloc.dart';
import 'presentation/bloc/sessions/sessions_bloc.dart';
import 'presentation/bloc/theme/theme_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set immersive dark status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0B0E14),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  await di.initDependencies();

  runApp(const OlssonApp());
}

class OlssonApp extends StatelessWidget {
  const OlssonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ThemeBloc(
            sharedPreferences: di.sl<SharedPreferences>(),
          )..add(LoadSavedThemeEvent()),
        ),
        BlocProvider(
          create: (_) => SessionsBloc(
            getSessionsUseCase: di.sl<GetSessionsUseCase>(),
            deleteSessionUseCase: di.sl<DeleteSessionUseCase>(),
          ),
        ),
        BlocProvider(
          create: (_) => ChatBloc(
            sendMessageUseCase: di.sl<SendMessageUseCase>(),
            verifySessionUseCase: di.sl<VerifySessionUseCase>(),
            retryTurnUseCase: di.sl<RetryTurnUseCase>(),
            getSessionHistoryUseCase: di.sl<GetSessionHistoryUseCase>(),
          ),
        ),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          final themeData = AppThemes.getTheme(themeState.themeMode);
          return MaterialApp.router(
            title: 'Olsson AI',
            debugShowCheckedModeBanner: false,
            theme: themeData.copyWith(
              textTheme: GoogleFonts.outfitTextTheme(themeData.textTheme),
            ),
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
