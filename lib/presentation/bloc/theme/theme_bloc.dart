import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:olsson_app/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class ThemeEvent {}

class ChangeThemeEvent extends ThemeEvent {
  final AppThemeMode themeMode;
  ChangeThemeEvent(this.themeMode);
}

class LoadSavedThemeEvent extends ThemeEvent {}

class ThemeState {
  final AppThemeMode themeMode;
  const ThemeState({required this.themeMode});
}

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final SharedPreferences sharedPreferences;
  static const String _themePrefKey = 'selected_theme_mode';

  ThemeBloc({required this.sharedPreferences})
      : super(const ThemeState(themeMode: AppThemeMode.cyberpunk)) {
    on<LoadSavedThemeEvent>(_onLoadSavedTheme);
    on<ChangeThemeEvent>(_onChangeTheme);
  }

  void _onLoadSavedTheme(LoadSavedThemeEvent event, Emitter<ThemeState> emit) {
    final savedIndex = sharedPreferences.getInt(_themePrefKey);
    if (savedIndex != null && savedIndex >= 0 && savedIndex < AppThemeMode.values.length) {
      emit(ThemeState(themeMode: AppThemeMode.values[savedIndex]));
    }
  }

  Future<void> _onChangeTheme(ChangeThemeEvent event, Emitter<ThemeState> emit) async {
    await sharedPreferences.setInt(_themePrefKey, event.themeMode.index);
    emit(ThemeState(themeMode: event.themeMode));
  }
}
