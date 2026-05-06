import 'package:flutter/material.dart';

import 'tab_content_view.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TabContentView(
      title: 'Cộng đồng',
      description: 'Nội dung cho trang cộng đồng sẽ được thêm ở đây.',
    );
  }
}
