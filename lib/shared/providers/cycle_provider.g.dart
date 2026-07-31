// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cycle_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(cycles)
final cyclesProvider = CyclesProvider._();

final class CyclesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Cycle>>,
          List<Cycle>,
          FutureOr<List<Cycle>>
        >
    with $FutureModifier<List<Cycle>>, $FutureProvider<List<Cycle>> {
  CyclesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cyclesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cyclesHash();

  @$internal
  @override
  $FutureProviderElement<List<Cycle>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Cycle>> create(Ref ref) {
    return cycles(ref);
  }
}

String _$cyclesHash() => r'8dc2adeed1e61921ee0dde76372fcacec658a0c9';

@ProviderFor(SelectedCycle)
final selectedCycleProvider = SelectedCycleProvider._();

final class SelectedCycleProvider
    extends $NotifierProvider<SelectedCycle, Cycle?> {
  SelectedCycleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedCycleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedCycleHash();

  @$internal
  @override
  SelectedCycle create() => SelectedCycle();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Cycle? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Cycle?>(value),
    );
  }
}

String _$selectedCycleHash() => r'46358d44764e3fe5123de3414c6b58bd2902dbab';

abstract class _$SelectedCycle extends $Notifier<Cycle?> {
  Cycle? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Cycle?, Cycle?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Cycle?, Cycle?>,
              Cycle?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
