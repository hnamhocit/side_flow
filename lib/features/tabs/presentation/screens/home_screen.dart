import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:side_flow/app/theme/app_theme.dart';
import 'package:side_flow/core/services/home_screen_widget_service.dart';
import 'package:side_flow/core/services/holiday_service.dart';
import 'package:side_flow/core/services/weather_service.dart';
import 'package:side_flow/core/services/widget_prompt_service.dart';
import 'package:side_flow/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:side_flow/features/tabs/presentation/screens/widget_prompt_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<_HomeHeaderData> _headerFuture;
  bool _hasCheckedWidgetPrompt = false;

  static const _items = [
    _HomeGridItem(
      title: 'Việc cần làm',
      iconAsset: 'assets/icons/todos.png',
      path: '/todos',
      tint: AppColors.success,
    ),
    _HomeGridItem(
      title: 'Ghi chú',
      iconAsset: 'assets/icons/notes.png',
      path: '/notes-space',
      tint: AppColors.violet500,
    ),
    _HomeGridItem(
      title: 'Lịch',
      iconAsset: 'assets/icons/calendar.png',
      path: '/calendar',
      tint: AppColors.warning,
    ),
    _HomeGridItem(
      title: 'Cộng đồng',
      iconAsset: 'assets/icons/community.png',
      path: '/community',
      tint: AppColors.blue500,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _headerFuture = _loadHeaderData();
    unawaited(HomeScreenWidgetService.syncTodayAgenda());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_maybeShowWidgetPrompt());
    });
  }

  Future<_HomeHeaderData> _loadHeaderData() async {
    final now = DateTime.now();
    final holidayService = HolidayService();
    final weatherService = WeatherService();

    try {
      final results = await Future.wait([
        holidayService.getTodayHoliday(date: now),
        weatherService.getCurrentWeather(),
      ]);

      return _HomeHeaderData(
        date: now,
        holiday: results[0] as HolidayInfo?,
        weather: results[1] as WeatherInfo?,
      );
    } catch (_) {
      return _HomeHeaderData(date: now);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthCubit cubit) => cubit.state.user);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FutureBuilder<_HomeHeaderData>(
            future: _headerFuture,
            builder: (context, snapshot) {
              final header =
                  snapshot.data ?? _HomeHeaderData(date: DateTime.now());
              final greeting = _greetingFor(header.date);
              final dateLabel = '${header.date.day}/${header.date.month}';
              final temperatureLabel = header.weather == null
                  ? '--°C'
                  : '${header.weather!.temperatureCelsius.round()}°C';

              return Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          header.holiday?.label ?? dateLabel,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: header.holiday != null
                                    ? AppColors.danger
                                    : AppColors.slate400,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$greeting, ${user?.displayName ?? 'bạn'}',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: AppColors.navy900,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadii.standard),
                      border: Border.all(color: AppColors.slate100),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.navy900.withValues(alpha: 0.05),
                          blurRadius: 18,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Text(
                      temperatureLabel,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.navy900,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.92,
            ),
            itemBuilder: (context, index) {
              final item = _items[index];
              return _HomeCard(item: item, onTap: () => context.go(item.path));
            },
          ),
        ],
      ),
    );
  }

  Future<void> _maybeShowWidgetPrompt() async {
    if (_hasCheckedWidgetPrompt || !mounted) return;
    _hasCheckedWidgetPrompt = true;

    try {
      await _headerFuture;
    } catch (_) {
      // Ignore header loading errors for the prompt flow.
    }

    if (!mounted) return;

    final hasPinnedWidget = await HomeScreenWidgetService.hasPinnedWidget();
    final shouldShow = await WidgetPromptService.shouldShowPrompt(
      hasPinnedWidget: hasPinnedWidget,
    );

    if (!mounted || !shouldShow) return;

    final result = await context.push<WidgetPromptResult>('/widget-prompt');

    await WidgetPromptService.markShownToday();

    if (result?.dontShowAgain == true) {
      await WidgetPromptService.dismissForever();
    }

    if (result?.addWidget == true) {
      await HomeScreenWidgetService.syncTodayAgenda();
      final pinned = await HomeScreenWidgetService.pinAgendaWidget();
      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              pinned
                  ? 'Đã gửi yêu cầu ghim widget. Nếu máy hỗ trợ, hãy xác nhận trên màn hình.'
                  : 'Máy của bạn có thể cần thêm widget bằng tay: giữ màn hình chính > Widgets > Side Flow.',
            ),
          ),
        );
    }
  }
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({required this.item, required this.onTap});

  final _HomeGridItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadii.standard),
          border: Border.all(color: AppColors.slate100),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy900.withValues(alpha: 0.05),
              blurRadius: 22,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 104,
              decoration: BoxDecoration(
                color: item.tint.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadii.standard),
                border: Border.all(color: item.tint.withValues(alpha: 0.14)),
                boxShadow: [
                  BoxShadow(
                    color: item.tint.withValues(alpha: 0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.standard),
                child: Center(
                  child: Transform.scale(
                    scale: 1.5,
                    child: Image.asset(
                      item.iconAsset,
                      width: 72,
                      height: 72,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
            const Spacer(),
            const SizedBox(height: 16),
            Text(
              item.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.navy900,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeGridItem {
  const _HomeGridItem({
    required this.title,
    required this.iconAsset,
    required this.path,
    required this.tint,
  });

  final String title;
  final String iconAsset;
  final String path;
  final Color tint;
}

class _HomeHeaderData {
  const _HomeHeaderData({required this.date, this.holiday, this.weather});

  final DateTime date;
  final HolidayInfo? holiday;
  final WeatherInfo? weather;
}

String _greetingFor(DateTime now) {
  final hour = now.hour;

  if (hour < 12) return 'Chào buổi sáng';
  if (hour < 18) return 'Chào buổi chiều';
  return 'Chào buổi tối';
}
