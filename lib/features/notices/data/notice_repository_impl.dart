import '../domain/notice.dart';
import '../domain/notice_repository.dart';
import 'mock_api.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  final MockApi api;

  NoticeRepositoryImpl(this.api);

  @override
  Future<List<Notice>> getNotices() async {
    final response = await api.getNotices();

    final List<Notice> notices = [];

    for (final item in response['notices']) {
      notices.add(Notice.fromJson(Map<String, dynamic>.from(item)));
    }

    return notices;
  }

  @override
  Future<void> markAsRead(String id) async {
    await api.markAsRead(id);
  }

  @override
  Future<void> setReadStatus(String id, bool isRead) async {
    await api.setReadStatus(id, isRead);
  }

  @override
  Future<void> markAllAsRead() async {
    await api.markAllAsRead();
  }

  @override
  void failNextLoad() {
    api.failNextLoad = true;
  }

  @override
  void failNextSave() {
    api.failNextSave = true;
  }
}
