import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101_app/features/notices/domain/notice.dart';

void main() {
  const notice = Notice(
    id: 'n_001',
    category: 'classes',
    titleEn: 'Class rescheduled',
    titleBn: 'ক্লাসের সময় পরিবর্তন',
    bodyEn: 'Class starts at 5 PM.',
    bodyBn: 'ক্লাস বিকাল ৫টায় শুরু হবে।',
    publishedAt: '09:45:00',
    isRead: false,
  );

  test('Notice is initially unread', () {
    expect(notice.isRead, false);
  });

  test('Notice can be marked as read', () {
    final updated = notice.copyWith(isRead: true);

    expect(updated.isRead, true);
    expect(notice.isRead, false);
  });

  test('Notice can be converted to and from JSON', () {
    final json = notice.toJson();
    final result = Notice.fromJson(json);

    expect(result, notice);
  });
}
