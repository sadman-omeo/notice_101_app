import 'package:material_ui/material_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/notice.dart';

class NoticeCard extends StatelessWidget {
  final Notice notice;
  final bool isExpanded;
  final VoidCallback onTap;

  const NoticeCard({
    super.key,
    required this.notice,
    required this.isExpanded,
    required this.onTap,
  });

  IconData getCategoryIcon() {
    switch (notice.category) {
      case 'classes':
        return Icons.school_outlined;
      case 'exams':
        return Icons.assignment_outlined;
      default:
        return Icons.campaign_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isBangla = context.locale.languageCode == 'bn';

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(
        bottom: AppTheme.smallSpacing,
      ),
      color: notice.isRead
          ? colors.surface
          : colors.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacing),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    getCategoryIcon(),
                    color: colors.primary,
                    size: 26,
                  ),
                  const SizedBox(width: AppTheme.spacing),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isBangla
                              ? notice.titleBn
                              : notice.titleEn,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: notice.isRead
                                ? FontWeight.normal
                                : FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppTheme.smallSpacing),
                        Text(
                          '${notice.category.tr()} • ${notice.publishedAt.substring(0, 5)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (!notice.isRead)
                    Text(
                      'new'.tr(),
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  const SizedBox(width: AppTheme.smallSpacing),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                  ),
                ],
              ),
              if (isExpanded) ...[
                const Divider(),
                Text(
                  isBangla ? notice.bodyBn : notice.bodyEn,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}