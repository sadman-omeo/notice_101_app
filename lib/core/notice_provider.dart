import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/notices/data/mock_api.dart';
import '../features/notices/data/notice_repository_impl.dart';
import '../features/notices/domain/notice_repository.dart';

part 'notice_provider.g.dart';

@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) {
  return NoticeRepositoryImpl(MockApi());
}
