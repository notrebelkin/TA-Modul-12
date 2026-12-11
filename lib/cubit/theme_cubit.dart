import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<bool> {
  final SharedPreferencesAsync prefs;

  ThemeCubit(this.prefs) : super(false) {
    loadTheme();
  }

  Future<void> loadTheme() async {
    final isDark = await prefs.getBool('dark_mode') ?? false;
    emit(isDark);
  }

  Future<void> toggleTheme(bool value) async {
    await prefs.setBool('dark_mode', value);
    emit(value);
  }
}