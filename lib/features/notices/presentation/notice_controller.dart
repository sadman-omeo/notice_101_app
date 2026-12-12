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
    if (_busy || state.isLoading) return;

    _busy = true;
    state = const AsyncLoading();

    try {
      final notices = await ref.read(noticeRepositoryProvider).getNotices();

      state = AsyncData(notices);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    } finally {
      _busy = false;
    }
  }

  Future<bool> markAsRead(String id) async {
    return setReadStatus(id, true);
  }

  Future<bool> setReadStatus(String id, bool isRead) async {
    final oldNotices = state.asData?.value;

    if (_busy || oldNotices == null) return false;

    if (!oldNotices.any((notice) => notice.id == id)) {
      return false;
    }

    final updatedNotices = oldNotices.map((notice) {
      if (notice.id == id) {
        return notice.copyWith(isRead: isRead);
      }

      return notice;
    }).toList();

    _busy = true;

    // Optimistic update
    state = AsyncData(updatedNotices);

    try {
      await ref.read(noticeRepositoryProvider).setReadStatus(id, isRead);

      return true;
    } catch (error) {
      // Restore the previous state if saving fails.
      state = AsyncData(oldNotices);

      return false;
    } finally {
      _busy = false;
    }
  }

  Future<bool> markAllAsRead() async {
    final oldNotices = state.asData?.value;

    if (_busy || oldNotices == null) return false;

    final updatedNotices = oldNotices.map((notice) {
      return notice.copyWith(isRead: true);
    }).toList();

    _busy = true;

    state = AsyncData(updatedNotices);

    try {
      await ref.read(noticeRepositoryProvider).markAllAsRead();

      return true;
    } catch (error) {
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
