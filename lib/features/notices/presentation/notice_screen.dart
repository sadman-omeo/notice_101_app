import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../core/theme/app_theme.dart';
import 'notice_controller.dart';
import 'notice_card.dart';
import 'notice_skeleton.dart';
import 'swipe_notice.dart';

class NoticeScreen extends ConsumerStatefulWidget {
  const NoticeScreen({super.key});

  @override
  ConsumerState<NoticeScreen> createState() => _NoticeScreenState();
}

class _NoticeScreenState extends ConsumerState<NoticeScreen> {
  bool unreadOnly = false;
  bool isSaving = false;

  String? expandedId;
  String selectedCategory = 'all';

  final categories = ['all', 'classes', 'exams', 'general'];

  @override
  Widget build(BuildContext context) {
    final noticeState = ref.watch(noticeControllerProvider);
    final controller = ref.read(noticeControllerProvider.notifier);

    final notices = noticeState.asData?.value ?? [];

    final unreadCount = notices.where((notice) {
      return !notice.isRead;
    }).length;

    final filteredNotices = notices.where((notice) {
      final matchesReadStatus =
          !unreadOnly || !notice.isRead || notice.id == expandedId;

      final matchesCategory =
          selectedCategory == 'all' || notice.category == selectedCategory;

      return matchesReadStatus && matchesCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('notices'.tr()),
        actions: [
          TextButton(
            onPressed: unreadCount == 0 || isSaving ? null : markAllRead,
            child: Text('mark_all_read'.tr()),
          ),
          IconButton(
            icon: const Icon(Icons.translate),
            onPressed: () {
              if (context.locale.languageCode == 'en') {
                context.setLocale(const Locale('bn'));
              } else {
                context.setLocale(const Locale('en'));
              }
            },
          ),
          PopupMenuButton<String>(
            tooltip: 'debug'.tr(),
            enabled: !isSaving && !noticeState.isLoading,
            onSelected: (value) {
              if (value == 'load') {
                controller.failNextLoad();
                refreshNotices();
              } else if (value == 'save') {
                controller.failNextSave();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'load', child: Text('fail_next_load'.tr())),
              PopupMenuItem(value: 'save', child: Text('fail_next_save'.tr())),
            ],
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacing,
              vertical: AppTheme.smallSpacing,
            ),
            child: Row(
              children: [
                ChoiceChip(
                  label: Text('all'.tr()),
                  selected: !unreadOnly,
                  onSelected: (selected) {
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
                  onSelected: (selected) {
                    setState(() {
                      unreadOnly = true;
                      expandedId = null;
                    });
                  },
                ),
              ],
            ),
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacing),
            child: Row(
              children: categories.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(right: AppTheme.smallSpacing),
                  child: ChoiceChip(
                    label: Text(category.tr()),
                    selected: selectedCategory == category,
                    onSelected: (selected) {
                      setState(() {
                        selectedCategory = category;
                        expandedId = null;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: AppTheme.smallSpacing),

          Expanded(
            child: noticeState.when(
              skipLoadingOnRefresh: false,

              loading: () => const NoticeSkeleton(),

              error: (error, stackTrace) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacing),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.cloud_off,
                          size: 48,
                          color: Theme.of(context).colorScheme.error,
                        ),

                        const SizedBox(height: AppTheme.spacing),

                        Text(
                          'load_error'.tr(),
                          style: Theme.of(context).textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: AppTheme.smallSpacing),

                        Text(
                          'load_error_message'.tr(),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: AppTheme.spacing),

                        OutlinedButton(
                          onPressed: refreshNotices,
                          child: Text('retry'.tr()),
                        ),
                      ],
                    ),
                  ),
                );
              },

              data: (notices) {
                if (filteredNotices.isEmpty) {
                  final caughtUp = unreadOnly && notices.isNotEmpty;

                  return RefreshIndicator(
                    onRefresh: refreshNotices,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: constraints.maxHeight,
                              child: Padding(
                                padding: const EdgeInsets.all(AppTheme.spacing),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      caughtUp
                                          ? Icons.check_circle_outline
                                          : Icons.notifications_none,
                                      size: 48,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),

                                    const SizedBox(height: AppTheme.spacing),

                                    Text(
                                      caughtUp
                                          ? 'caught_up'.tr()
                                          : 'no_notices'.tr(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge,
                                      textAlign: TextAlign.center,
                                    ),

                                    const SizedBox(
                                      height: AppTheme.smallSpacing,
                                    ),

                                    Text(
                                      caughtUp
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

                return RefreshIndicator(
                  onRefresh: refreshNotices,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),

                    padding: const EdgeInsets.all(AppTheme.smallSpacing),

                    itemCount: filteredNotices.length,

                    itemBuilder: (context, index) {
                      final notice = filteredNotices[index];

                      return SwipeNotice(
                        key: ValueKey(notice.id),
                        enabled: !isSaving,

                        onSwipe: (isRead) {
                          if (notice.isRead != isRead) {
                            changeReadStatus(notice.id, isRead, showUndo: true);
                          }
                        },

                        child: NoticeCard(
                          notice: notice,
                          isExpanded: expandedId == notice.id,
                          onTap: () {
                            openNotice(notice.id, notice.isRead);
                          },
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

  Future<void> refreshNotices() async {
    if (isSaving) return;

    ScaffoldMessenger.of(context).clearSnackBars();

    await ref.read(noticeControllerProvider.notifier).refresh();
  }

  Future<void> openNotice(String id, bool isRead) async {
    if (isSaving) return;

    setState(() {
      if (expandedId == id) {
        expandedId = null;
      } else {
        expandedId = id;
      }
    });

    if (expandedId == id && !isRead) {
      await changeReadStatus(id, true);
    }
  }

  Future<void> changeReadStatus(
    String id,
    bool isRead, {
    bool showUndo = false,
  }) async {
    if (isSaving) return;

    final noticeState = ref.read(noticeControllerProvider);
    final notices = noticeState.asData?.value;

    if (notices == null || noticeState.isLoading) return;

    final matchingNotices = notices.where((notice) => notice.id == id);

    if (matchingNotices.isEmpty) return;

    final previousStatus = matchingNotices.first.isRead;

    if (previousStatus == isRead) return;

    ScaffoldMessenger.of(context).clearSnackBars();

    setState(() {
      isSaving = true;

      if (showUndo) {
        expandedId = null;
      }
    });

    final success = await ref
        .read(noticeControllerProvider.notifier)
        .setReadStatus(id, isRead);

    if (!mounted) return;

    setState(() {
      isSaving = false;
    });

    if (!success) {
      showSaveError(() {
        changeReadStatus(id, isRead, showUndo: showUndo);
      });

      return;
    }

    if (showUndo) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isRead ? 'marked_read'.tr() : 'marked_unread'.tr()),

          duration: const Duration(seconds: 4),

          action: SnackBarAction(
            label: 'undo'.tr(),

            onPressed: () {
              changeReadStatus(id, previousStatus);
            },
          ),
        ),
      );
    }
  }

  Future<void> markAllRead() async {
    if (isSaving) return;

    ScaffoldMessenger.of(context).clearSnackBars();

    setState(() {
      isSaving = true;
      expandedId = null;
    });

    final success = await ref
        .read(noticeControllerProvider.notifier)
        .markAllAsRead();

    if (!mounted) return;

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

        action: SnackBarAction(label: 'retry'.tr(), onPressed: retry),
      ),
    );
  }
}
