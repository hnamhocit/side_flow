import 'package:flutter/material.dart';

import 'tab_content_view.dart';

class TodosScreen extends StatelessWidget {
  const TodosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TabContentView(
      title: 'Việc cần làm',
      description: 'Nội dung cho trang việc cần làm sẽ được thêm ở đây.',
    );
  }
}
