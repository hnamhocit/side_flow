import 'package:flutter/material.dart';

import 'tab_content_view.dart';

class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TabContentView(
      title: 'Planner',
      description: 'Nội dung cho trang planner sẽ được thêm ở đây.',
    );
  }
}
