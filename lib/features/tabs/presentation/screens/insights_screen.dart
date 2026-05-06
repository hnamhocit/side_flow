import 'package:flutter/material.dart';

import 'tab_content_view.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TabContentView(
      title: 'Insights',
      description: 'Nội dung cho trang insights sẽ được thêm ở đây.',
    );
  }
}
