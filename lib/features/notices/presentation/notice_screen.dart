import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../core/theme/app_theme.dart';
import 'notice_controller.dart';
import 'notice_card.dart';
import 'notice_skeleton.dart';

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
      return !unreadOnly ||
          !notice.isRead ||
          notice.id == expandedId;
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

          // Language switch
          IconButton(
            tooltip: 'language'.tr(),
            icon: const Icon(Icons.translate),
            onPressed: () {
              if (context.locale.languageCode == 'en') {
                context.setLocale(const Locale('bn'));
              } else {
                context.setLocale(const Locale('en'));
              }
            },
          ),

          // Debug options
          PopupMenuButton<String>(
            tooltip: 'debug'.tr(),
            enabled: !isSaving && !noticeState.isLoading,
            onSelected: (value) {
              if (value == 'load') {
                controller.failNextLoad();
                controller.refresh();
              }

              if (value == 'save') {
                controller.failNextSave();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'load',
                child: Text('fail_next_load'.tr()),
              ),
              PopupMenuItem(
                value: 'save',
                child: Text('fail_next_save'.tr()),
              ),
            ],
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
                      expandedId = null;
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
                      expandedId = null;
                    });
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: noticeState.when(
              skipLoadingOnRefresh: false,

              // Loading state
              loading: () => const NoticeSkeleton(),

              // Error state
              error: (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacing),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.cloud_off_outlined,
                        size: 64,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(height: AppTheme.spacing),
                      Text(
                        'load_error'.tr(),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppTheme.smallSpacing),
                      Text(
                        'load_error_message'.tr(),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppTheme.spacing),
                      OutlinedButton(
                        onPressed: controller.refresh,
                        child: Text('retry'.tr()),
                      ),
                    ],
                  ),
                ),
              ),

              data: (_) {
                // Empty state
                if (filteredNotices.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: controller.refresh,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return ListView(
                          physics:
                          const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: constraints.maxHeight,
                              child: Padding(
                                padding: const EdgeInsets.all(
                                  AppTheme.spacing,
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                  MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      unreadOnly && notices.isNotEmpty
                                          ? Icons.check_circle_outline
                                          : Icons.notifications_none,
                                      size: 64,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                                    const SizedBox(
                                      height: AppTheme.spacing,
                                    ),
                                    Text(
                                      unreadOnly && notices.isNotEmpty
                                          ? 'caught_up'.tr()
                                          : 'no_notices'.tr(),
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge,
                                    ),
                                    const SizedBox(
                                      height: AppTheme.smallSpacing,
                                    ),
                                    Text(
                                      unreadOnly && notices.isNotEmpty
                                          ? 'caught_up_message'.tr()
                                          : 'no_notices_message'.tr(),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  );
                }

                // Notice list
                return RefreshIndicator(
                  onRefresh: controller.refresh,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppTheme.spacing),
                    itemCount: filteredNotices.length,
                    itemBuilder: (context, index) {
                      final notice = filteredNotices[index];

                      return NoticeCard(
                        key: ValueKey(notice.id),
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
      expandedId = null;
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