// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dashboardSummary)
final dashboardSummaryProvider = DashboardSummaryProvider._();

final class DashboardSummaryProvider
    extends
        $FunctionalProvider<
          DashboardSummary,
          DashboardSummary,
          DashboardSummary
        >
    with $Provider<DashboardSummary> {
  DashboardSummaryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dashboardSummaryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dashboardSummaryHash();

  @$internal
  @override
  $ProviderElement<DashboardSummary> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DashboardSummary create(Ref ref) {
    return dashboardSummary(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DashboardSummary value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DashboardSummary>(value),
    );
  }
}

String _$dashboardSummaryHash() => r'f1d6fac793feafa601399873cf190ed66e7c8e55';
