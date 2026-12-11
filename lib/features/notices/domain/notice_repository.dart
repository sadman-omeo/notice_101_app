import 'notice.dart';

abstract class NoticeRepository {
  Future<List<Notice>> getNotices();

  Future<void> markAsRead(String id);

  Future<void> markAllAsRead();

  void failNextLoad();

  void failNextSave();
}