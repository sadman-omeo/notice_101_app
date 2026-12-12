import 'notice.dart';

abstract class NoticeRepository {
  Future<List<Notice>> getNotices();

  Future<void> markAsRead(String id);

  Future<void> markAllAsRead();

  Future<void> setReadStatus(String id, bool isRead);

  void failNextLoad();

  void failNextSave();
}
