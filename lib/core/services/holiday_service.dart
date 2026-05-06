import 'package:dio/dio.dart';

class HolidayService {
  HolidayService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  Future<HolidayInfo?> getTodayHoliday({
    required DateTime date,
    String countryCode = 'VN',
  }) async {
    final response = await _dio.get<List<dynamic>>(
      'https://date.nager.at/api/v3/PublicHolidays/${date.year}/$countryCode',
    );

    final target = _formatDate(date);
    final holidays = response.data ?? const [];

    for (final item in holidays) {
      if (item is! Map<String, dynamic>) continue;
      if (item['date'] != target) continue;

      return HolidayInfo(
        label:
            (item['localName'] as String?) ??
            (item['name'] as String?) ??
            '${date.day}/${date.month}',
      );
    }

    return null;
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

class HolidayInfo {
  const HolidayInfo({required this.label});

  final String label;
}
