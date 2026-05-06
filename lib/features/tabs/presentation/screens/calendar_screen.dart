import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:side_flow/app/theme/app_theme.dart';
import 'package:side_flow/core/services/mock_calendar_data_service.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, this.openComposerOnStart = false});

  final bool openComposerOnStart;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const _weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
  static const _months = [
    'Tháng 1',
    'Tháng 2',
    'Tháng 3',
    'Tháng 4',
    'Tháng 5',
    'Tháng 6',
    'Tháng 7',
    'Tháng 8',
    'Tháng 9',
    'Tháng 10',
    'Tháng 11',
    'Tháng 12',
  ];
  late final DateTime _today;
  late DateTime _visibleMonth;
  late DateTime _selectedDate;
  late final Map<String, List<CalendarEventData>> _events;

  @override
  void initState() {
    super.initState();
    _today = _dateOnly(DateTime.now());
    _visibleMonth = DateTime(_today.year, _today.month);
    _selectedDate = _today;
    _events = MockCalendarDataService.buildEvents(_today);

    if (widget.openComposerOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _openCreateEventSheet(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final calendarDays = _calendarDays();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompactHeight = constraints.maxHeight < 760;
        final dayHeaderHeight = isCompactHeight ? 36.0 : 42.0;
        final dayAspectRatio = constraints.maxHeight < 700
            ? 1.02
            : constraints.maxHeight < 820
            ? 0.9
            : 0.76;
        final bottomInset = MediaQuery.of(context).padding.bottom;
        final quickAddBottomOffset = bottomInset + 28.0;

        return Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${_months[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.navy900,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        _MonthActionButton(
                          icon: Icons.chevron_left_rounded,
                          onTap: () => _shiftMonth(-1),
                        ),
                        const SizedBox(width: 10),
                        _MonthActionButton(
                          icon: Icons.chevron_right_rounded,
                          onTap: () => _shiftMonth(1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Chạm vào ngày để xem nhanh task và lịch hẹn',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.slate400,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _jumpToToday,
                          child: const Text('Hôm nay'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppRadii.standard),
                        border: Border.all(color: AppColors.slate100),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.navy900.withValues(alpha: 0.05),
                            blurRadius: 24,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.standard),
                        child: Column(
                          children: [
                            Row(
                              children: List.generate(_weekdays.length, (
                                index,
                              ) {
                                final isLast = index == _weekdays.length - 1;

                                return Expanded(
                                  child: Container(
                                    height: dayHeaderHeight,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.14),
                                      border: Border(
                                        right: isLast
                                            ? BorderSide.none
                                            : BorderSide(
                                                color: theme.colorScheme.primary
                                                    .withValues(alpha: 0.12),
                                              ),
                                        bottom: BorderSide(
                                          color: theme.colorScheme.primary
                                              .withValues(alpha: 0.12),
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      _weekdays[index],
                                      style: theme.textTheme.labelLarge
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: calendarDays.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 7,
                                    mainAxisSpacing: 0,
                                    crossAxisSpacing: 0,
                                    childAspectRatio: dayAspectRatio,
                                  ),
                              itemBuilder: (context, index) {
                                final day = calendarDays[index];
                                final isSelected = _isSameDate(
                                  day.date,
                                  _selectedDate,
                                );
                                final isToday = _isSameDate(day.date, _today);
                                final isCurrentMonth =
                                    day.date.month == _visibleMonth.month &&
                                    day.date.year == _visibleMonth.year;
                                final dayEvents =
                                    _events[_dateKey(day.date)] ??
                                    const <CalendarEventData>[];

                                return _CalendarDayTile(
                                  index: index,
                                  day: day.date,
                                  isSelected: isSelected,
                                  isToday: isToday,
                                  isCurrentMonth: isCurrentMonth,
                                  dayEvents: dayEvents,
                                  onTap: () => _selectDate(context, day.date),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 20,
              bottom: quickAddBottomOffset,
              child: _QuickAddButton(
                onTap: () => _openCreateEventSheet(context),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _selectDate(BuildContext context, DateTime date) async {
    setState(() {
      _selectedDate = date;
      _visibleMonth = DateTime(date.year, date.month);
    });

    await _openScheduleSheet(context);
  }

  Future<void> _openScheduleSheet(BuildContext context) {
    final selectedEvents =
        _events[_dateKey(_selectedDate)] ?? const <CalendarEventData>[];
    final initialSize = switch (selectedEvents.length) {
      >= 4 => 0.8,
      >= 2 => 0.7,
      _ => 0.58,
    };

    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: false,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.navy900.withValues(alpha: 0.24),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: initialSize,
          minChildSize: 0.52,
          maxChildSize: 0.92,
          expand: false,
          builder: (context, scrollController) {
            return _SchedulePanel(
              selectedDate: _selectedDate,
              events: selectedEvents,
              scrollController: scrollController,
              onClose: () => Navigator.of(sheetContext).pop(),
            );
          },
        );
      },
    );
  }

  Future<void> _openCreateEventSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: false,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.navy900.withValues(alpha: 0.24),
      builder: (sheetContext) {
        return const _CreateEventSheet();
      },
    );
  }

  void _shiftMonth(int offset) {
    setState(() {
      _visibleMonth = DateTime(
        _visibleMonth.year,
        _visibleMonth.month + offset,
      );
    });
  }

  void _jumpToToday() {
    setState(() {
      _selectedDate = _today;
      _visibleMonth = DateTime(_today.year, _today.month);
    });
  }

  List<_CalendarDay> _calendarDays() {
    final firstDayOfMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month,
      1,
    );
    final leadingDays = firstDayOfMonth.weekday - 1;
    final firstVisibleDay = firstDayOfMonth.subtract(
      Duration(days: leadingDays),
    );

    return List.generate(42, (index) {
      final date = firstVisibleDay.add(Duration(days: index));
      return _CalendarDay(date);
    });
  }

  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  String _dateKey(DateTime date) {
    final normalized = _dateOnly(date);
    return '${normalized.year}-${normalized.month}-${normalized.day}';
  }
}

class _MonthActionButton extends StatelessWidget {
  const _MonthActionButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: AppColors.slate700),
        ),
      ),
    );
  }
}

class _QuickAddButton extends StatelessWidget {
  const _QuickAddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.primary,
      borderRadius: BorderRadius.circular(20),
      elevation: 10,
      shadowColor: AppColors.navy900.withValues(alpha: 0.16),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: const SizedBox(
          width: 56,
          height: 56,
          child: Icon(Icons.add_rounded, color: Colors.white),
        ),
      ),
    );
  }
}

class _CalendarDayTile extends StatelessWidget {
  const _CalendarDayTile({
    required this.index,
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.isCurrentMonth,
    required this.dayEvents,
    required this.onTap,
  });

  final int index;
  final DateTime day;
  final bool isSelected;
  final bool isToday;
  final bool isCurrentMonth;
  final List<CalendarEventData> dayEvents;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isFirstColumn = index % 7 == 0;
    final isLastColumn = index % 7 == 6;
    final hasEvents = dayEvents.isNotEmpty;
    final eventCount = dayEvents.length;
    final eventHighlight = switch (eventCount) {
      >= 4 => 0.28,
      3 => 0.22,
      2 => 0.18,
      1 => 0.14,
      _ => 0.0,
    };
    final background = isSelected
        ? AppColors.navy900
        : isToday
        ? AppColors.blue500
        : hasEvents
        ? AppColors.blue500.withValues(alpha: eventHighlight)
        : Colors.white;

    final foreground = isSelected || isToday
        ? Colors.white
        : !isCurrentMonth
        ? AppColors.slate400.withValues(alpha: 0.55)
        : hasEvents
        ? AppColors.blue500
        : AppColors.slate400;
    final borderColor = isSelected
        ? AppColors.navy900
        : isToday
        ? AppColors.blue500.withValues(alpha: hasEvents ? 0.28 : 0.42)
        : AppColors.slate100;
    final dotsColor = isSelected || isToday
        ? Colors.white
        : hasEvents
        ? AppColors.blue500
        : AppColors.slate400.withValues(alpha: 0.45);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
        decoration: BoxDecoration(
          color: background,
          border: Border(
            left: isFirstColumn
                ? BorderSide(color: borderColor)
                : BorderSide.none,
            right: isLastColumn
                ? BorderSide(color: borderColor)
                : const BorderSide(color: AppColors.slate100),
            bottom: BorderSide(color: borderColor),
          ),
        ),
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          style:
              theme.textTheme.titleSmall?.copyWith(
                color: foreground,
                fontWeight: hasEvents ? FontWeight.w800 : FontWeight.w700,
              ) ??
              const TextStyle(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${day.day}'),
              const Spacer(),
              SizedBox(
                height: 8,
                child: eventCount == 0
                    ? null
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: List.generate(
                          eventCount > 5 ? 5 : eventCount,
                          (index) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                            width: 4,
                            height: 4,
                            margin: EdgeInsets.only(
                              right:
                                  index == (eventCount > 5 ? 5 : eventCount) - 1
                                  ? 0
                                  : 2,
                            ),
                            decoration: BoxDecoration(
                              color: dotsColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});

  final CalendarEventData event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = event.color;
    final borderColor = accent?.withValues(alpha: 0.22) ?? AppColors.slate100;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.standard),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy900.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (accent != null) ...[
            Container(
              width: 4,
              height: 72,
              margin: const EdgeInsets.only(right: 14),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(AppRadii.full),
              ),
            ),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.navy900,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                _EventMetaRow(
                  icon: LucideIcons.clock,
                  text: event.time,
                  color: AppColors.slate700,
                ),
                const SizedBox(height: 8),
                _EventMetaRow(
                  icon: event.mapLink?.trim().isNotEmpty == true
                      ? LucideIcons.map
                      : LucideIcons.mapPin,
                  text: event.mapLink?.trim().isNotEmpty == true
                      ? event.mapLink!
                      : event.location,
                  color: event.mapLink?.trim().isNotEmpty == true
                      ? AppColors.blue500
                      : AppColors.slate400,
                ),
                if (event.phoneReminder.isEnabled ||
                    event.alarmReminder.isEnabled) ...[
                  const SizedBox(height: 14),
                  Container(height: 1, color: AppColors.slate100),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (event.phoneReminder.isEnabled)
                        _ReminderSummaryChip(
                          icon: LucideIcons.bell,
                          label:
                              'Thông báo • ${event.phoneReminder.timing.label}',
                          accent: accent,
                        ),
                      if (event.alarmReminder.isEnabled)
                        _ReminderSummaryChip(
                          icon: LucideIcons.alarmClock,
                          label: 'Alarm • ${event.alarmReminder.timing.label}',
                          accent: accent,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EventMetaRow extends StatelessWidget {
  const _EventMetaRow({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReminderSummaryChip extends StatelessWidget {
  const _ReminderSummaryChip({
    required this.icon,
    required this.label,
    this.accent,
  });

  final IconData icon;
  final String label;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final highlight = accent ?? AppColors.blue500;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: highlight.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: highlight),
          const SizedBox(width: 7),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: highlight,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateEventSheet extends StatefulWidget {
  const _CreateEventSheet();

  @override
  State<_CreateEventSheet> createState() => _CreateEventSheetState();
}

class _CreateEventSheetState extends State<_CreateEventSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _locationController;
  late final TextEditingController _hexController;
  late DateTime _eventDate;
  late TimeOfDay _startTime;
  late TimeOfDay _reminderTime;
  TimeOfDay? _endTime;
  bool _hasEndTime = false;
  bool _phoneReminderEnabled = true;
  bool _alarmEnabled = false;
  Color? _selectedColor = AppColors.blue500;
  HSVColor _customColor = HSVColor.fromColor(AppColors.blue500);
  bool _useCustomColor = false;

  static const _colorChoices = [
    null,
    AppColors.blue500,
    AppColors.success,
    AppColors.warning,
    AppColors.violet500,
    AppColors.danger,
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: 'Cuộc họp mới');
    _locationController = TextEditingController(text: 'Meeting room A');
    _hexController = TextEditingController(
      text: _colorToHex(_customColor.toColor()),
    );
    final now = DateTime.now();
    _eventDate = DateTime(now.year, now.month, now.day);
    _startTime = TimeOfDay(hour: now.hour, minute: 0);
    _reminderTime = _startTime;
    _endTime = TimeOfDay(hour: (now.hour + 1) % 24, minute: 0);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _hexController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.slate100,
                borderRadius: BorderRadius.circular(AppRadii.full),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Tạo nhanh sự kiện',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.navy900,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const _FormLabel(label: 'Tên sự kiện'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _titleController,
                      decoration: _inputDecoration('Ví dụ: Review sprint'),
                    ),
                    const SizedBox(height: 16),
                    const _FormLabel(label: 'Thời gian'),
                    const SizedBox(height: 8),
                    _PreviewField(
                      icon: LucideIcons.calendarDays,
                      label: 'Ngày',
                      text: _dateLabel(_eventDate),
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: 10),
                    _PreviewField(
                      icon: LucideIcons.clock3,
                      label: 'Bắt đầu',
                      text: _timeLabel(_startTime),
                      onTap: _pickStartTime,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Thêm giờ kết thúc',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.navy900,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Switch(
                          value: _hasEndTime,
                          onChanged: (value) {
                            setState(() {
                              _hasEndTime = value;
                              _endTime ??= TimeOfDay(
                                hour: (_startTime.hour + 1) % 24,
                                minute: _startTime.minute,
                              );
                            });
                          },
                        ),
                      ],
                    ),
                    if (_hasEndTime) ...[
                      const SizedBox(height: 2),
                      _PreviewField(
                        icon: LucideIcons.clock4,
                        label: 'Kết thúc',
                        text: _timeLabel(_endTime ?? _startTime),
                        onTap: _pickEndTime,
                      ),
                    ],
                    const SizedBox(height: 16),
                    const _FormLabel(label: 'Địa điểm'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _locationController,
                            keyboardType: TextInputType.streetAddress,
                            decoration: _inputDecoration(
                              'Ví dụ: 88 Phan Văn Hân, TP HCM hoặc Google Maps link',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Material(
                          color: AppColors.blue500.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: _openLocationPicker,
                            child: const SizedBox(
                              width: 52,
                              height: 52,
                              child: Icon(
                                LucideIcons.map,
                                color: AppColors.blue500,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const _FormLabel(label: 'Màu sự kiện'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ..._colorChoices.map((color) {
                          final isSelected =
                              !_useCustomColor && color == _selectedColor;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _useCustomColor = false;
                                _selectedColor = color;
                                if (color != null) {
                                  _customColor = HSVColor.fromColor(color);
                                  _syncHexField();
                                }
                              });
                            },
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: color ?? Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.navy900
                                      : color ?? AppColors.slate100,
                                  width: isSelected ? 2 : 1.2,
                                ),
                              ),
                              child: color == null
                                  ? const Icon(
                                      Icons.horizontal_rule_rounded,
                                      color: AppColors.slate400,
                                    )
                                  : null,
                            ),
                          );
                        }),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _useCustomColor = true;
                              _selectedColor = _customColor.toColor();
                              _syncHexField();
                            });
                          },
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFFF7A59),
                                  Color(0xFFFACC15),
                                  Color(0xFF34D399),
                                  Color(0xFF60A5FA),
                                  Color(0xFFA78BFA),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _useCustomColor
                                    ? AppColors.navy900
                                    : Colors.white,
                                width: _useCustomColor ? 2 : 1.2,
                              ),
                              boxShadow: _useCustomColor
                                  ? [
                                      BoxShadow(
                                        color: AppColors.navy900.withValues(
                                          alpha: 0.08,
                                        ),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.colorize_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_useCustomColor) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            AppRadii.standard,
                          ),
                          border: Border.all(
                            color: AppColors.navy900,
                            width: 1.6,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: _customColor.toColor(),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Màu tùy chỉnh',
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              color: AppColors.navy900,
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Kéo để chọn hoặc nhập HEX',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: AppColors.slate400,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.blue500.withValues(
                                      alpha: 0.12,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.full,
                                    ),
                                  ),
                                  child: Text(
                                    'Đang dùng',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: AppColors.blue500,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            _ColorPickerBar(
                              hue: _customColor.hue,
                              thumbColor: _customColor.toColor(),
                              onChanged: (value) {
                                setState(() {
                                  _customColor = _customColor.withHue(value);
                                  _selectedColor = _customColor.toColor();
                                  _useCustomColor = true;
                                  _syncHexField();
                                });
                              },
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _hexController,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9a-fA-F]'),
                                ),
                                LengthLimitingTextInputFormatter(6),
                              ],
                              textCapitalization: TextCapitalization.characters,
                              decoration: _inputDecoration('Ví dụ: 3B82F6')
                                  .copyWith(
                                    prefixText: '#',
                                    suffixIcon: _hexController.text.length == 6
                                        ? Padding(
                                            padding: const EdgeInsets.all(14),
                                            child: Container(
                                              width: 18,
                                              height: 18,
                                              decoration: BoxDecoration(
                                                color: _customColor.toColor(),
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          )
                                        : null,
                                  ),
                              onChanged: _handleHexChanged,
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    _ReminderEditorBlock(
                      phoneReminderEnabled: _phoneReminderEnabled,
                      alarmEnabled: _alarmEnabled,
                      reminderTime: _reminderTime,
                      onPhoneToggle: (_phoneReminderEnabled && !_alarmEnabled)
                          ? null
                          : (value) {
                              setState(() => _phoneReminderEnabled = value);
                            },
                      onAlarmToggle: (_alarmEnabled && !_phoneReminderEnabled)
                          ? null
                          : (value) {
                              setState(() => _alarmEnabled = value);
                            },
                      onReminderTimeTap: _pickReminderTime,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Đóng'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Xem UI'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.slate50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.standard),
        borderSide: const BorderSide(color: AppColors.slate100),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.standard),
        borderSide: const BorderSide(color: AppColors.slate100),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.standard),
        borderSide: const BorderSide(color: AppColors.blue500),
      ),
    );
  }

  String _dateLabel(DateTime date) {
    final today = DateTime.now();
    final isToday =
        date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;

    return isToday
        ? 'Hôm nay, ${date.day}/${date.month}'
        : '${date.day}/${date.month}/${date.year}';
  }

  String _timeLabel(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() {
      _eventDate = DateTime(picked.year, picked.month, picked.day);
    });
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );

    if (picked == null) return;

    setState(() {
      final previousStartTime = _startTime;
      _startTime = picked;
      final shouldSyncReminder =
          _reminderTime.hour == previousStartTime.hour &&
          _reminderTime.minute == previousStartTime.minute;
      if (shouldSyncReminder) {
        _reminderTime = picked;
      }
      if (_hasEndTime && _endTime != null) {
        final startMinutes = picked.hour * 60 + picked.minute;
        final endMinutes = _endTime!.hour * 60 + _endTime!.minute;
        if (endMinutes <= startMinutes) {
          _endTime = TimeOfDay(
            hour: (picked.hour + 1) % 24,
            minute: picked.minute,
          );
        }
      }
    });
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _endTime ?? _startTime,
    );

    if (picked == null) return;

    setState(() {
      _endTime = picked;
    });
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );

    if (picked == null) return;

    setState(() {
      _reminderTime = picked;
    });
  }

  Future<void> _openLocationPicker() async {
    final selection = await showModalBottomSheet<_LocationSuggestion>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _LocationPickerSheet(initialQuery: _locationController.text);
      },
    );

    if (selection == null) return;

    setState(() {
      _locationController.text = selection.displayValue;
    });
  }

  void _handleHexChanged(String value) {
    if (value.length != 6) return;

    final parsed = _tryParseHex(value);
    if (parsed == null) return;

    setState(() {
      _customColor = HSVColor.fromColor(parsed);
      _selectedColor = parsed;
      _useCustomColor = true;
    });
  }

  void _syncHexField() {
    _hexController.value = TextEditingValue(
      text: _colorToHex(_customColor.toColor()),
      selection: TextSelection.collapsed(offset: _hexController.text.length),
    );
  }

  String _colorToHex(Color color) {
    return color.toARGB32().toRadixString(16).substring(2).toUpperCase();
  }

  Color? _tryParseHex(String value) {
    final normalized = value.replaceAll('#', '').trim();
    if (normalized.length != 6) return null;
    final intValue = int.tryParse(normalized, radix: 16);
    if (intValue == null) return null;
    return Color(0xFF000000 | intValue);
  }
}

class _FormLabel extends StatelessWidget {
  const _FormLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: AppColors.navy900,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _LocationPickerSheet extends StatefulWidget {
  const _LocationPickerSheet({required this.initialQuery});

  final String initialQuery;

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  static final _searchService = _OpenStreetMapSearchService(Dio());
  static const _defaultCenter = LatLng(10.7769, 106.7009);

  late final TextEditingController _searchController;
  late final MapController _mapController;
  Timer? _searchDebounce;
  List<_LocationSuggestion> _results = const [];
  _LocationSuggestion? _selectedSuggestion;
  bool _isLoading = false;
  bool _hasSearched = false;
  String? _errorText;
  int _searchToken = 0;
  LatLng _mapCenter = _defaultCenter;
  double _mapZoom = 11.8;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _mapController = MapController();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String rawValue) {
    final query = rawValue.trim();
    _searchDebounce?.cancel();
    _searchToken += 1;

    if (query.isEmpty) {
      setState(() {
        _hasSearched = false;
        _isLoading = false;
        _results = const [];
        _errorText = null;
      });
      return;
    }

    final currentToken = _searchToken;
    setState(() {
      _hasSearched = true;
      _isLoading = true;
      _errorText = null;
    });

    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      _searchPlaces(query, currentToken);
    });
  }

  Future<void> _searchPlaces(String query, int currentToken) async {
    try {
      final results = await _searchService.search(query: query);

      if (!mounted || currentToken != _searchToken) return;

      setState(() {
        _isLoading = false;
        _results = results;
        _errorText = null;
      });
    } on _OpenStreetMapSearchException catch (error) {
      if (!mounted || currentToken != _searchToken) return;

      setState(() {
        _isLoading = false;
        _results = const [];
        _errorText = error.message;
      });
    } catch (_) {
      if (!mounted || currentToken != _searchToken) return;

      setState(() {
        _isLoading = false;
        _results = const [];
        _errorText = 'Không thể tìm địa điểm lúc này. Vui lòng thử lại.';
      });
    }
  }

  void _selectSuggestion(_LocationSuggestion suggestion) {
    setState(() {
      _selectedSuggestion = suggestion;
      _mapCenter = suggestion.point;
      _mapZoom = suggestion.zoom;
    });
    _mapController.move(suggestion.point, suggestion.zoom);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.72,
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.slate100,
                  borderRadius: BorderRadius.circular(AppRadii.full),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Chọn địa điểm',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.navy900,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      decoration: InputDecoration(
                        hintText: 'Tìm địa chỉ hoặc địa điểm',
                        filled: true,
                        fillColor: AppColors.slate50,
                        prefixIcon: const Icon(
                          LucideIcons.search,
                          size: 18,
                          color: AppColors.slate400,
                        ),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  _onSearchChanged('');
                                },
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: AppColors.slate400,
                                ),
                              ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppRadii.standard,
                          ),
                          borderSide: const BorderSide(
                            color: AppColors.slate100,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppRadii.standard,
                          ),
                          borderSide: const BorderSide(
                            color: AppColors.slate100,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppRadii.standard,
                          ),
                          borderSide: const BorderSide(
                            color: AppColors.blue500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.standard),
                  child: Container(
                    height: 220,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.slate100),
                      borderRadius: BorderRadius.circular(AppRadii.standard),
                    ),
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: _mapCenter,
                        initialZoom: _mapZoom,
                        interactionOptions: const InteractionOptions(
                          flags:
                              InteractiveFlag.drag |
                              InteractiveFlag.pinchZoom |
                              InteractiveFlag.doubleTapZoom,
                        ),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.sideflow.app',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _selectedSuggestion?.point ?? _mapCenter,
                              width: 44,
                              height: 44,
                              child: const Icon(
                                LucideIcons.mapPinned,
                                color: AppColors.blue500,
                                size: 34,
                              ),
                            ),
                          ],
                        ),
                        RichAttributionWidget(
                          alignment: AttributionAlignment.bottomLeft,
                          attributions: const [
                            TextSourceAttribution('OpenStreetMap contributors'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_selectedSuggestion != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.slate50,
                      borderRadius: BorderRadius.circular(AppRadii.standard),
                      border: Border.all(color: AppColors.slate100),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedSuggestion!.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: AppColors.navy900,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (_selectedSuggestion!.subtitle.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            _selectedSuggestion!.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.slate400,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () => Navigator.of(
                              context,
                            ).pop<_LocationSuggestion>(_selectedSuggestion),
                            child: const Text('Dùng địa điểm này'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const Divider(height: 1, color: AppColors.slate100),
              Expanded(
                child: !_hasSearched
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Text(
                            'Nhập địa chỉ để tìm, map sẽ tự zoom tới khu vực đó rồi bạn chọn nhanh hơn.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.slate400,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                    : _isLoading
                    ? const Center(
                        child: SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        ),
                      )
                    : _errorText != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Text(
                            _errorText!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.slate400,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                    : _results.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: Text(
                            'Chưa có gợi ý phù hợp cho từ khóa này.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.slate400,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                        itemCount: _results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final suggestion = _results[index];

                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(
                                AppRadii.standard,
                              ),
                              onTap: () => _selectSuggestion(suggestion),
                              child: Ink(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.standard,
                                  ),
                                  border: Border.all(color: AppColors.slate100),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: AppColors.blue500.withValues(
                                          alpha: 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        LucideIcons.mapPinned,
                                        size: 18,
                                        color: AppColors.blue500,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            suggestion.title,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                                  color: AppColors.navy900,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            suggestion.subtitle,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color: AppColors.slate400,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationSuggestion {
  const _LocationSuggestion({
    required this.title,
    required this.subtitle,
    required this.mapLink,
    required this.latitude,
    required this.longitude,
  });

  static _LocationSuggestion? fromNominatim(Map<String, dynamic> raw) {
    final displayName = raw['display_name'] as String?;
    final latitude = double.tryParse('${raw['lat'] ?? ''}');
    final longitude = double.tryParse('${raw['lon'] ?? ''}');

    if (displayName == null ||
        displayName.trim().isEmpty ||
        latitude == null ||
        longitude == null) {
      return null;
    }

    final segments = displayName
        .split(',')
        .map((segment) => segment.trim())
        .where((segment) => segment.isNotEmpty)
        .toList();
    final title = segments.isNotEmpty ? segments.first : displayName.trim();
    final subtitle = segments.length > 1
        ? segments.skip(1).join(', ')
        : (raw['type'] as String? ?? '');

    return _LocationSuggestion(
      title: title,
      subtitle: subtitle,
      mapLink:
          'https://www.openstreetmap.org/?mlat=$latitude&mlon=$longitude#map=16/$latitude/$longitude',
      latitude: latitude,
      longitude: longitude,
    );
  }

  final String title;
  final String subtitle;
  final String mapLink;
  final double latitude;
  final double longitude;

  LatLng get point => LatLng(latitude, longitude);

  double get zoom => 16;

  String get displayValue => subtitle.isNotEmpty ? '$title, $subtitle' : title;
}

class _OpenStreetMapSearchService {
  _OpenStreetMapSearchService(this._dio);

  final Dio _dio;

  Future<List<_LocationSuggestion>> search({required String query}) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        'https://nominatim.openstreetmap.org/search',
        queryParameters: <String, dynamic>{
          'q': query,
          'format': 'jsonv2',
          'limit': 8,
          'countrycodes': 'vn',
          'addressdetails': 1,
        },
        options: Options(
          headers: <String, String>{
            'Accept-Language': 'vi',
            'User-Agent': 'side_flow/1.0 (calendar location picker)',
          },
        ),
      );

      final suggestions = (response.data ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .toList();

      return suggestions
          .map(_LocationSuggestion.fromNominatim)
          .whereType<_LocationSuggestion>()
          .toList();
    } on DioException {
      throw const _OpenStreetMapSearchException(
        'Không thể kết nối dịch vụ tìm địa điểm lúc này.',
      );
    }
  }
}

class _OpenStreetMapSearchException implements Exception {
  const _OpenStreetMapSearchException(this.message);

  final String message;
}

class _PreviewField extends StatelessWidget {
  const _PreviewField({
    required this.icon,
    required this.label,
    required this.text,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.standard),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.slate50,
            borderRadius: BorderRadius.circular(AppRadii.standard),
            border: Border.all(color: AppColors.slate100),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: AppColors.slate700),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.slate400,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      text,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.navy900,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.slate400,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReminderEditorBlock extends StatelessWidget {
  const _ReminderEditorBlock({
    required this.phoneReminderEnabled,
    required this.alarmEnabled,
    required this.reminderTime,
    required this.onPhoneToggle,
    required this.onAlarmToggle,
    required this.onReminderTimeTap,
  });

  final bool phoneReminderEnabled;
  final bool alarmEnabled;
  final TimeOfDay reminderTime;
  final ValueChanged<bool>? onPhoneToggle;
  final ValueChanged<bool>? onAlarmToggle;
  final VoidCallback onReminderTimeTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasActiveReminder = phoneReminderEnabled || alarmEnabled;
    final activeCount = (phoneReminderEnabled ? 1 : 0) + (alarmEnabled ? 1 : 0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.standard),
        border: Border.all(color: AppColors.slate100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nhắc nhở',
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.navy900,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Chọn ít nhất một loại nhắc cho sự kiện này.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.slate400,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          _ReminderToggleTile(
            title: 'Thông báo điện thoại',
            icon: LucideIcons.bell,
            isEnabled: phoneReminderEnabled,
            onChanged: onPhoneToggle,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: AppColors.slate100),
          ),
          _ReminderToggleTile(
            title: 'Alarm',
            icon: LucideIcons.alarmClock,
            isEnabled: alarmEnabled,
            onChanged: onAlarmToggle,
          ),
          if (hasActiveReminder) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.slate50,
                borderRadius: BorderRadius.circular(AppRadii.standard),
                border: Border.all(color: AppColors.slate100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Thời gian thông báo',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.navy900,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activeCount == 1
                        ? 'Ngày nhắc sẽ theo ngày bắt đầu. Bạn chưa thể tắt loại nhắc duy nhất này.'
                        : 'Ngày nhắc sẽ theo ngày bắt đầu và áp dụng chung cho các loại đang bật.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.slate400,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _PreviewField(
                    icon: LucideIcons.clock3,
                    label: 'Giờ thông báo',
                    text:
                        '${reminderTime.hour.toString().padLeft(2, '0')}:${reminderTime.minute.toString().padLeft(2, '0')}',
                    onTap: onReminderTimeTap,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReminderToggleTile extends StatelessWidget {
  const _ReminderToggleTile({
    required this.title,
    required this.icon,
    required this.isEnabled,
    required this.onChanged,
  });

  final String title;
  final IconData icon;
  final bool isEnabled;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLocked = isEnabled && onChanged == null;

    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isEnabled
                ? AppColors.blue500.withValues(alpha: 0.12)
                : AppColors.slate50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 17,
            color: isEnabled ? AppColors.blue500 : AppColors.slate400,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.navy900,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (isLocked) ...[
                const SizedBox(height: 2),
                Text(
                  'Cần giữ ít nhất một loại nhắc.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.slate400,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
        Switch(value: isEnabled, onChanged: onChanged),
      ],
    );
  }
}

class _ColorPickerBar extends StatelessWidget {
  const _ColorPickerBar({
    required this.hue,
    required this.thumbColor,
    required this.onChanged,
  });

  final double hue;
  final Color thumbColor;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final thumbLeft = width <= 24 ? 0.0 : (hue / 360) * (width - 24);

        void update(Offset localPosition) {
          final dx = localPosition.dx.clamp(0.0, width);
          final nextHue = width == 0 ? 0.0 : (dx / width) * 360;
          onChanged(nextHue);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kéo để chọn màu',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.slate700,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onHorizontalDragUpdate: (details) =>
                  update(details.localPosition),
              onTapDown: (details) => update(details.localPosition),
              child: Stack(
                children: [
                  Container(
                    height: 32,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadii.full),
                      border: Border.all(color: AppColors.slate100),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFFF0000),
                          Color(0xFFFFFF00),
                          Color(0xFF00FF00),
                          Color(0xFF00FFFF),
                          Color(0xFF0000FF),
                          Color(0xFFFF00FF),
                          Color(0xFFFF0000),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: thumbLeft,
                    top: 4,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: thumbColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.navy900.withValues(alpha: 0.16),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SchedulePanel extends StatelessWidget {
  const _SchedulePanel({
    required this.selectedDate,
    required this.events,
    required this.scrollController,
    required this.onClose,
  });

  final DateTime selectedDate;
  final List<CalendarEventData> events;
  final ScrollController scrollController;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy900.withValues(alpha: 0.12),
            blurRadius: 36,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.slate100,
                borderRadius: BorderRadius.circular(AppRadii.full),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lịch trong ngày ${selectedDate.day}/${selectedDate.month}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.navy900,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          events.isEmpty
                              ? 'Chưa có mục nào'
                              : '${events.length} mục',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.slate400,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: onClose,
                      child: const SizedBox(
                        width: 40,
                        height: 40,
                        child: Icon(
                          Icons.close_rounded,
                          color: AppColors.slate700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.slate100),
            Expanded(
              child: events.isEmpty
                  ? ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(20),
                      children: [
                        Text(
                          'Ngày này đang trống. Bạn có thể thêm cuộc hẹn hoặc công việc mới.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.slate700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                      itemCount: events.length,
                      itemBuilder: (context, index) {
                        return _EventCard(event: events[index]);
                      },
                    ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.slate100)),
              ),
              child: FilledButton.icon(
                onPressed: onClose,
                icon: const Icon(Icons.open_in_new_rounded),
                label: const Text('Mở app để xem chi tiết'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarDay {
  const _CalendarDay(this.date);

  final DateTime date;
}
