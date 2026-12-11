import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/notice_provider.dart';
import '../domain/notice.dart';

part 'notice_controller.g.dart';

@Riverpod(keepAlive: true)
class NoticeController extends _$NoticeController {
  bool _busy = false;

  @override
  Future<List<Notice>> build() async {
    return ref.read(noticeRepositoryProvider).getNotices();
  }

  Future<void> refresh() async {
    if (_busy || state.isLoading) {
      return;
    }

    _busy = true;
    state = const AsyncLoading();

    try {
      final notices = await ref
          .read(noticeRepositoryProvider)
          .getNotices();

      state = AsyncData(notices);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    } finally {
      _busy = false;
    }
  }

  Future<bool> markAsRead(String id) async {
    final oldNotices = state.asData?.value;

    if (_busy || oldNotices == null) {
      return true;
    }

    final updatedNotices = <Notice>[];

    for (final notice in oldNotices) {
      if (notice.id == id && !notice.isRead) {
        updatedNotices.add(notice.copyWith(isRead: true));
      } else {
        updatedNotices.add(notice);
      }
    }

    _busy = true;
    state = AsyncData(updatedNotices);

    try {
      await ref.read(noticeRepositoryProvider).markAsRead(id);
      return true;
    } catch (_) {
      state = AsyncData(oldNotices);
      return false;
    } finally {
      _busy = false;
    }
  }

  Future<bool> markAllAsRead() async {
    final oldNotices = state.asData?.value;

    if (_busy || oldNotices == null) {
      return true;
    }

    final updatedNotices = <Notice>[];

    for (final notice in oldNotices) {
      updatedNotices.add(notice.copyWith(isRead: true));
    }

    _busy = true;
    state = AsyncData(updatedNotices);

    try {
      await ref.read(noticeRepositoryProvider).markAllAsRead();
      return true;
    } catch (_) {
      state = AsyncData(oldNotices);
      return false;
    } finally {
      _busy = false;
    }
  }

  void failNextLoad() {
    ref.read(noticeRepositoryProvider).failNextLoad();
  }

  void failNextSave() {
    ref.read(noticeRepositoryProvider).failNextSave();
  }
}