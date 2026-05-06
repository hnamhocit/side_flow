import 'package:flutter/material.dart';

import 'tab_content_view.dart';

class NotesSpaceScreen extends StatelessWidget {
  const NotesSpaceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TabContentView(
      title: 'Ghi chú',
      description: 'Nội dung cho không gian ghi chú sẽ được thêm ở đây.',
    );
  }
}
