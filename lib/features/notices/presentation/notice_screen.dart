import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../core/theme/app_theme.dart';
import 'notice_controller.dart';
import 'notice_card.dart';

class NoticeScreen extends ConsumerStatefulWidget {
  const NoticeScreen({super.key});

  @override
  ConsumerState<NoticeScreen> createState() => _NoticeScreenState();
}

class _NoticeScreenState extends ConsumerState<NoticeScreen> {
  bool unreadOnly = false;
  String? expandedId;
  bool isSaving = false;

  @override
  Widget build(BuildContext context) {
    final noticeState = ref.watch(noticeControllerProvider);
    final controller = ref.read(noticeControllerProvider.notifier);

    final notices = noticeState.asData?.value ?? [];

    final unreadCount = notices.where(
          (notice) => !notice.isRead,
    ).length;

    final filteredNotices = notices.where((notice) {
      return !unreadOnly || !notice.isRead;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('notices'.tr()),
        actions: [
          TextButton(
            onPressed: unreadCount == 0 || isSaving
                ? null
                : markAllRead,
            child: Text('mark_all_read'.tr()),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacing),
            child: Row(
              children: [
                ChoiceChip(
                  label: Text('all'.tr()),
                  selected: !unreadOnly,
                  onSelected: (_) {
                    setState(() {
                      unreadOnly = false;
                    });
                  },
                ),
                const SizedBox(width: AppTheme.smallSpacing),
                ChoiceChip(
                  label: Text('${'unread'.tr()} ($unreadCount)'),
                  selected: unreadOnly,
                  onSelected: (_) {
                    setState(() {
                      unreadOnly = true;
                    });
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: noticeState.when(
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stackTrace) => Center(
                child: ElevatedButton(
                  onPressed: controller.refresh,
                  child: Text('retry'.tr()),
                ),
              ),
              data: (_) {
                if (filteredNotices.isEmpty) {
                  return Center(
                    child: Text(
                      unreadOnly
                          ? 'caught_up'.tr()
                          : 'no_notices'.tr(),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.refresh,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppTheme.spacing),
                    itemCount: filteredNotices.length,
                    itemBuilder: (context, index) {
                      final notice = filteredNotices[index];

                      return NoticeCard(
                        notice: notice,
                        isExpanded: expandedId == notice.id,
                        onTap: () => openNotice(
                          notice.id,
                          notice.isRead,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> openNotice(String id, bool isRead) async {
    if (isSaving) {
      return;
    }

    setState(() {
      expandedId = expandedId == id ? null : id;
    });

    if (!isRead && expandedId == id) {
      await saveNotice(id);
    }
  }

  Future<void> saveNotice(String id) async {
    if (isSaving) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    final success = await ref
        .read(noticeControllerProvider.notifier)
        .markAsRead(id);

    if (!mounted) {
      return;
    }

    setState(() {
      isSaving = false;
    });

    if (!success) {
      showSaveError(() => saveNotice(id));
    }
  }

  Future<void> markAllRead() async {
    if (isSaving) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    final success = await ref
        .read(noticeControllerProvider.notifier)
        .markAllAsRead();

    if (!mounted) {
      return;
    }

    setState(() {
      isSaving = false;
    });

    if (!success) {
      showSaveError(markAllRead);
    }
  }

  void showSaveError(VoidCallback retry) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('save_error'.tr()),
        action: SnackBarAction(
          label: 'retry'.tr(),
          onPressed: retry,
        ),
      ),
    );
  }
}