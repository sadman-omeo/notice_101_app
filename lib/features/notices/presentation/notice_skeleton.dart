import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class NoticeSkeleton extends StatelessWidget {
  const NoticeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;

    return ListView.builder(
      padding: const EdgeInsets.all(AppTheme.spacing),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(
            bottom: AppTheme.smallSpacing,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.spacing),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: AppTheme.spacing),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 14,
                        width: double.infinity,
                        color: color,
                      ),
                      const SizedBox(height: AppTheme.smallSpacing),
                      Container(
                        height: 10,
                        width: 100,
                        color: color,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}