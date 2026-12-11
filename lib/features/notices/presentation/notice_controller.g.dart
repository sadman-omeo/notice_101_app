// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NoticeController)
final noticeControllerProvider = NoticeControllerProvider._();

final class NoticeControllerProvider
    extends $AsyncNotifierProvider<NoticeController, List<Notice>> {
  NoticeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeControllerHash();

  @$internal
  @override
  NoticeController create() => NoticeController();
}

String _$noticeControllerHash() => r'61dc9f29f97d3a41507f993331e81afeebdcc649';

abstract class _$NoticeController extends $AsyncNotifier<List<Notice>> {
  FutureOr<List<Notice>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Notice>>, List<Notice>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Notice>>, List<Notice>>,
              AsyncValue<List<Notice>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
