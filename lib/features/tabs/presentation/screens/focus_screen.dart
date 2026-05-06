import 'package:flutter/material.dart';

import 'tab_content_view.dart';

class FocusScreen extends StatelessWidget {
  const FocusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TabContentView(
      title: 'Focus',
      description: 'Nội dung cho trang focus sẽ được thêm ở đây.',
    );
  }
}
