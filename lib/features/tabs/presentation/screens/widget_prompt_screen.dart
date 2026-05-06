import 'package:flutter/material.dart';
import 'package:side_flow/app/theme/app_theme.dart';

class WidgetPromptScreen extends StatefulWidget {
  const WidgetPromptScreen({super.key});

  @override
  State<WidgetPromptScreen> createState() => _WidgetPromptScreenState();
}

class _WidgetPromptScreenState extends State<WidgetPromptScreen> {
  bool _dontShowAgain = false;

  static const _items = [
    _WidgetPromptItem(
      title: 'Lịch',
      subtitle:
          'Xem nhanh lịch hẹn và sự kiện hôm nay ngay ngoài màn hình chính.',
      icon: Icons.calendar_month_rounded,
      accent: AppColors.blue500,
    ),
    _WidgetPromptItem(
      title: 'Ghi chú',
      subtitle: 'Giữ những ghi chú quan trọng trong tầm mắt khi mở điện thoại.',
      icon: Icons.sticky_note_2_rounded,
      accent: AppColors.violet500,
    ),
    _WidgetPromptItem(
      title: 'Việc cần làm',
      subtitle: 'Theo dõi nhanh task sắp đến để không bỏ lỡ việc quan trọng.',
      icon: Icons.checklist_rounded,
      accent: AppColors.success,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: () {
                    Navigator.of(context).pop(const WidgetPromptResult());
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Thêm widget ngoài màn hình chính',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: AppColors.navy900,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Bạn có thể ghim nhanh các mục như Lịch, Ghi chú và Việc cần làm để xem ngay mà không cần mở app.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.slate700,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 18),
              ..._items.map((item) => _WidgetPromptTile(item: item)),
              const SizedBox(height: 8),
              InkWell(
                borderRadius: BorderRadius.circular(AppRadii.standard),
                onTap: () {
                  setState(() => _dontShowAgain = !_dontShowAgain);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _dontShowAgain,
                        onChanged: (value) {
                          setState(() => _dontShowAgain = value ?? false);
                        },
                      ),
                      Expanded(
                        child: Text(
                          'Không hiện lại',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.navy900,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop(
                          WidgetPromptResult(dontShowAgain: _dontShowAgain),
                        );
                      },
                      child: const Text('Để sau'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(context).pop(
                          WidgetPromptResult(
                            addWidget: true,
                            dontShowAgain: _dontShowAgain,
                          ),
                        );
                      },
                      child: const Text('Thêm widget'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WidgetPromptResult {
  const WidgetPromptResult({
    this.addWidget = false,
    this.dontShowAgain = false,
  });

  final bool addWidget;
  final bool dontShowAgain;
}

class _WidgetPromptItem {
  const _WidgetPromptItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
}

class _WidgetPromptTile extends StatelessWidget {
  const _WidgetPromptTile({required this.item});

  final _WidgetPromptItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.standard),
        border: Border.all(color: AppColors.slate100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: item.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, color: item.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.navy900,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.slate700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
