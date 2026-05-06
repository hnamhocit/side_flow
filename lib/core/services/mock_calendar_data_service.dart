import 'package:flutter/material.dart';
import 'package:side_flow/app/theme/app_theme.dart';

class MockCalendarDataService {
  const MockCalendarDataService._();

  static Map<String, List<CalendarEventData>> buildEvents(
    DateTime referenceDate,
  ) {
    DateTime day(int offset) => referenceDate.add(Duration(days: offset));

    return {
      dateKey(day(0)): [
        const CalendarEventData(
          title: 'Họp team sprint',
          time: '09:00 - 10:30',
          location: 'Meeting room A',
          mapLink: 'https://maps.google.com/?q=Meeting+room+A',
          color: AppColors.blue500,
          phoneReminder: ReminderSettingData(
            isEnabled: true,
            timing: ReminderTimingData.atStart,
          ),
          alarmReminder: ReminderSettingData(
            isEnabled: true,
            timing: ReminderTimingData.atStart,
          ),
        ),
        const CalendarEventData(
          title: 'Review wireframe lịch',
          time: '14:00 - 15:00',
          location: 'Figma call',
          color: AppColors.warning,
          phoneReminder: ReminderSettingData(
            isEnabled: true,
            timing: ReminderTimingData.atStart,
          ),
        ),
      ],
      dateKey(day(1)): [
        const CalendarEventData(
          title: 'Gym sau giờ làm',
          time: '18:30 - 20:00',
          location: 'The New Gym',
          mapLink: 'https://maps.google.com/?q=The+New+Gym',
          color: AppColors.success,
          alarmReminder: ReminderSettingData(
            isEnabled: true,
            timing: ReminderTimingData.atStart,
          ),
        ),
      ],
      dateKey(day(2)): [
        const CalendarEventData(
          title: '1:1 với mentor',
          time: '11:00 - 11:45',
          location: 'Online',
          color: AppColors.violet500,
          phoneReminder: ReminderSettingData(
            isEnabled: true,
            timing: ReminderTimingData.atStart,
          ),
        ),
      ],
      dateKey(day(-2)): [
        const CalendarEventData(
          title: 'Ăn tối với gia đình',
          time: '19:00 - 21:00',
          location: 'Nhà hàng Boathouse',
          color: AppColors.danger,
          phoneReminder: ReminderSettingData(
            isEnabled: true,
            timing: ReminderTimingData.atStart,
          ),
          alarmReminder: ReminderSettingData(
            isEnabled: true,
            timing: ReminderTimingData.atStart,
          ),
        ),
      ],
      dateKey(day(5)): [
        const CalendarEventData(
          title: 'Deadline gửi báo cáo',
          time: '08:30 - 09:00',
          location: 'Workspace',
          phoneReminder: ReminderSettingData(
            isEnabled: true,
            timing: ReminderTimingData.atStart,
          ),
        ),
        const CalendarEventData(
          title: 'Cà phê với bạn cũ',
          time: '16:30 - 17:30',
          location: 'District 1',
          color: AppColors.warning,
          phoneReminder: ReminderSettingData(
            isEnabled: true,
            timing: ReminderTimingData.atStart,
          ),
          alarmReminder: ReminderSettingData(
            isEnabled: true,
            timing: ReminderTimingData.atStart,
          ),
        ),
      ],
      dateKey(day(9)): [
        const CalendarEventData(
          title: 'Khám sức khỏe định kỳ',
          time: '08:00 - 09:30',
          location: 'City Clinic',
          color: AppColors.success,
          phoneReminder: ReminderSettingData(
            isEnabled: true,
            timing: ReminderTimingData.atStart,
          ),
        ),
      ],
    };
  }

  static List<CalendarEventData> buildAgendaPreview(
    DateTime referenceDate, {
    int maxItems = 3,
  }) {
    return buildAgendaPreviewEntries(
      referenceDate,
      maxItems: maxItems,
    ).map((entry) => entry.event).toList();
  }

  static List<CalendarAgendaPreviewEntry> buildAgendaPreviewEntries(
    DateTime referenceDate, {
    int maxItems = 3,
  }) {
    final today = dateOnly(referenceDate);
    final events = buildEvents(today);
    final orderedDates =
        events.keys
            .map(_parseDateKey)
            .whereType<DateTime>()
            .where((date) => !date.isBefore(today))
            .toList()
          ..sort();

    final preview = <CalendarAgendaPreviewEntry>[];
    for (final date in orderedDates) {
      final dayEvents = events[dateKey(date)] ?? const <CalendarEventData>[];
      preview.addAll(
        dayEvents.map(
          (event) => CalendarAgendaPreviewEntry(date: date, event: event),
        ),
      );
      if (preview.length >= maxItems) {
        return preview.take(maxItems).toList();
      }
    }

    return preview;
  }

  static String dateKey(DateTime date) {
    final normalized = dateOnly(date);
    return '${normalized.year}-${normalized.month}-${normalized.day}';
  }

  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime? _parseDateKey(String raw) {
    final parts = raw.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    return DateTime(year, month, day);
  }
}

class CalendarAgendaPreviewEntry {
  const CalendarAgendaPreviewEntry({required this.date, required this.event});

  final DateTime date;
  final CalendarEventData event;
}

class CalendarEventData {
  const CalendarEventData({
    required this.title,
    required this.time,
    required this.location,
    this.mapLink,
    this.color,
    this.phoneReminder = const ReminderSettingData(),
    this.alarmReminder = const ReminderSettingData(),
  });

  final String title;
  final String time;
  final String location;
  final String? mapLink;
  final Color? color;
  final ReminderSettingData phoneReminder;
  final ReminderSettingData alarmReminder;
}

class ReminderSettingData {
  const ReminderSettingData({
    this.isEnabled = false,
    this.timing = ReminderTimingData.atStart,
  });

  final bool isEnabled;
  final ReminderTimingData timing;
}

enum ReminderTimingData {
  atStart,
  minutes5Before,
  minutes15Before,
  minutes30Before,
  hour1Before,
  day1Before,
}

extension ReminderTimingDataLabel on ReminderTimingData {
  String get label {
    return switch (this) {
      ReminderTimingData.atStart => 'Ngay lúc bắt đầu',
      ReminderTimingData.minutes5Before => '5 phút trước',
      ReminderTimingData.minutes15Before => '15 phút trước',
      ReminderTimingData.minutes30Before => '30 phút trước',
      ReminderTimingData.hour1Before => '1 giờ trước',
      ReminderTimingData.day1Before => '1 ngày trước',
    };
  }
}
