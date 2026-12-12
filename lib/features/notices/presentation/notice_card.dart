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
    final colors = Theme.of(context).colorScheme;
    final isBangla = context.locale.languageCode == 'bn';

    final title = isBangla ? notice.titleBn : notice.titleEn;

    final body = isBangla ? notice.bodyBn : notice.bodyEn;

    final attachment = notice.attachmentUrl;

    return Card(
      color: notice.isRead ? colors.surface : colors.primaryContainer,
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
                  Icon(getCategoryIcon(), color: colors.primary, size: 26),
                  const SizedBox(width: AppTheme.smallSpacing),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: notice.isRead
                                ? FontWeight.normal
                                : FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${notice.category.tr()} • '
                          '${notice.publishedAt.substring(0, 5)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (!notice.isRead)
                    Padding(
                      padding: const EdgeInsets.only(
                        right: AppTheme.smallSpacing,
                      ),
                      child: Text(
                        'new'.tr(),
                        style: TextStyle(
                          color: colors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                  ),
                ],
              ),
              if (isExpanded) ...[
                const Divider(),

                Text(body),

                if (attachment != null && attachment.isNotEmpty) ...[
                  const SizedBox(height: AppTheme.smallSpacing),

                  ActionChip(
                    avatar: Icon(
                      Icons.picture_as_pdf_outlined,
                      size: 18,
                      color: colors.primary,
                    ),
                    label: Text(attachment.split('/').last),
                    onPressed: () {
                      // Mock attachment. No file is opened.
                    },
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
