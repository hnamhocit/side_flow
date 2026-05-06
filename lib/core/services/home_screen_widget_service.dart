import 'dart:io';

import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:side_flow/app/theme/app_theme.dart';
import 'package:side_flow/core/services/mock_calendar_data_service.dart';

class HomeScreenWidgetService {
  const HomeScreenWidgetService._();

  static const String androidWidgetName = 'SideFlowAgendaWidgetProvider';
  static const String androidQualifiedWidgetName =
      'com.example.side_flow.SideFlowAgendaWidgetProvider';
  static const MethodChannel _channel = MethodChannel('side_flow/home_widget');

  static Future<void> syncTodayAgenda() async {
    if (!Platform.isAndroid) return;

    final now = DateTime.now();
    final today = MockCalendarDataService.dateOnly(now);
    final items =
        (MockCalendarDataService.buildEvents(
                  today,
                )[MockCalendarDataService.dateKey(today)] ??
                const <CalendarEventData>[])
            .take(3)
            .map(
              (event) => CalendarAgendaPreviewEntry(date: today, event: event),
            )
            .toList();

    await Future.wait<bool?>([
      HomeWidget.saveWidgetData<String>('sf_widget_title', 'Lịch hôm nay'),
      HomeWidget.saveWidgetData<String>(
        'sf_widget_empty',
        items.isEmpty ? 'true' : 'false',
      ),
      HomeWidget.saveWidgetData<String>(
        'sf_widget_item_1',
        items.isNotEmpty
            ? '${items[0].event.time}  ${items[0].event.title}'
            : '',
      ),
      HomeWidget.saveWidgetData<String>(
        'sf_widget_item_1_meta',
        items.isNotEmpty ? items[0].event.location : '',
      ),
      HomeWidget.saveWidgetData<String>(
        'sf_widget_item_2',
        items.length > 1
            ? '${items[1].event.time}  ${items[1].event.title}'
            : '',
      ),
      HomeWidget.saveWidgetData<String>(
        'sf_widget_item_2_meta',
        items.length > 1 ? items[1].event.location : '',
      ),
      HomeWidget.saveWidgetData<String>(
        'sf_widget_item_3',
        items.length > 2
            ? '${items[2].event.time}  ${items[2].event.title}'
            : '',
      ),
      HomeWidget.saveWidgetData<String>(
        'sf_widget_item_3_meta',
        items.length > 2 ? items[2].event.location : '',
      ),
      HomeWidget.saveWidgetData<int>(
        'sf_widget_item_1_color',
        items.isNotEmpty
            ? _toneColorForEntry(items[0], now).toARGB32()
            : AppColors.navy900.toARGB32(),
      ),
      HomeWidget.saveWidgetData<int>(
        'sf_widget_item_2_color',
        items.length > 1
            ? _toneColorForEntry(items[1], now).toARGB32()
            : AppColors.navy900.toARGB32(),
      ),
      HomeWidget.saveWidgetData<int>(
        'sf_widget_item_3_color',
        items.length > 2
            ? _toneColorForEntry(items[2], now).toARGB32()
            : AppColors.navy900.toARGB32(),
      ),
      HomeWidget.saveWidgetData<String>(
        'sf_widget_item_1_done',
        items.isNotEmpty && _isPastEntry(items[0], now) ? 'true' : 'false',
      ),
      HomeWidget.saveWidgetData<String>(
        'sf_widget_item_2_done',
        items.length > 1 && _isPastEntry(items[1], now) ? 'true' : 'false',
      ),
      HomeWidget.saveWidgetData<String>(
        'sf_widget_item_3_done',
        items.length > 2 && _isPastEntry(items[2], now) ? 'true' : 'false',
      ),
    ]);

    await HomeWidget.updateWidget(name: androidWidgetName);
  }

  static Future<bool> canRequestPinWidget() async {
    if (!Platform.isAndroid) return false;
    return await HomeWidget.isRequestPinWidgetSupported() ?? false;
  }

  static Future<bool> hasPinnedWidget() async {
    if (!Platform.isAndroid) return false;

    try {
      return await _channel.invokeMethod<bool>('hasPinnedWidget') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> pinAgendaWidget() async {
    if (!Platform.isAndroid) return false;

    final isSupported = await canRequestPinWidget();
    if (!isSupported) return false;

    await HomeWidget.requestPinWidget(
      qualifiedAndroidName: androidQualifiedWidgetName,
    );
    return true;
  }

  static Color _toneColorForEntry(
    CalendarAgendaPreviewEntry entry,
    DateTime now,
  ) {
    final range = _extractTimeRange(entry.event.time);
    final eventDate = MockCalendarDataService.dateOnly(entry.date);
    final nowDate = MockCalendarDataService.dateOnly(now);

    if (eventDate == nowDate && range != null) {
      final start = DateTime(
        entry.date.year,
        entry.date.month,
        entry.date.day,
        range.startHour,
        range.startMinute,
      );
      final end = DateTime(
        entry.date.year,
        entry.date.month,
        entry.date.day,
        range.endHour,
        range.endMinute,
      );

      if (!now.isBefore(start) && now.isBefore(end)) {
        return AppColors.blue500;
      }

      if (now.isAfter(end)) {
        return AppColors.slate400;
      }

      final diff = start.difference(now);
      if (diff.inMinutes >= 0 && diff.inHours < 3) {
        return AppColors.danger;
      }
    }

    return AppColors.navy900;
  }

  static bool _isPastEntry(CalendarAgendaPreviewEntry entry, DateTime now) {
    final range = _extractTimeRange(entry.event.time);
    if (range == null) return false;

    final end = DateTime(
      entry.date.year,
      entry.date.month,
      entry.date.day,
      range.endHour,
      range.endMinute,
    );

    return now.isAfter(end);
  }

  static _TimeRange? _extractTimeRange(String raw) {
    final parts = raw.split(' - ');
    if (parts.length != 2) return null;
    final start = _parseTime(parts[0]);
    final end = _parseTime(parts[1]);
    if (start == null || end == null) return null;
    return _TimeRange(
      startHour: start.$1,
      startMinute: start.$2,
      endHour: end.$1,
      endMinute: end.$2,
    );
  }

  static (int, int)? _parseTime(String raw) {
    final parts = raw.trim().split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return (hour, minute);
  }
}

class _TimeRange {
  const _TimeRange({
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
  });

  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
}
