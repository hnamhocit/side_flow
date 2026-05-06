import 'package:shared_preferences/shared_preferences.dart';

class WidgetPromptService {
  const WidgetPromptService._();

  static const String _lastShownDateKey = 'widget_prompt_last_shown_date';
  static const String _dismissForeverKey = 'widget_prompt_dismiss_forever';

  static Future<bool> shouldShowPrompt({
    required bool hasPinnedWidget,
    DateTime? now,
  }) async {
    if (hasPinnedWidget) return false;

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_dismissForeverKey) ?? false) return false;

    final current = _dateOnly(now ?? DateTime.now());
    final lastShownRaw = prefs.getString(_lastShownDateKey);
    if (lastShownRaw == null) return true;

    return lastShownRaw != _storageDate(current);
  }

  static Future<void> markShownToday({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    final current = _dateOnly(now ?? DateTime.now());
    await prefs.setString(_lastShownDateKey, _storageDate(current));
  }

  static Future<void> dismissForever() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dismissForeverKey, true);
  }

  static DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static String _storageDate(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }
}
