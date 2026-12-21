// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interest_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(InterestController)
final interestControllerProvider = InterestControllerProvider._();

final class InterestControllerProvider
    extends $NotifierProvider<InterestController, InterestState> {
  InterestControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'interestControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$interestControllerHash();

  @$internal
  @override
  InterestController create() => InterestController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InterestState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InterestState>(value),
    );
  }
}

String _$interestControllerHash() =>
    r'd924dacc27b17935b33cb3746afe79962d2fc7a3';

abstract class _$InterestController extends $Notifier<InterestState> {
  InterestState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<InterestState, InterestState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<InterestState, InterestState>,
              InterestState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(interestCalculation)
final interestCalculationProvider = InterestCalculationProvider._();

final class InterestCalculationProvider
    extends
        $FunctionalProvider<
          CalculationResult,
          CalculationResult,
          CalculationResult
        >
    with $Provider<CalculationResult> {
  InterestCalculationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'interestCalculationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$interestCalculationHash();

  @$internal
  @override
  $ProviderElement<CalculationResult> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CalculationResult create(Ref ref) {
    return interestCalculation(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CalculationResult value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CalculationResult>(value),
    );
  }
}

String _$interestCalculationHash() =>
    r'bd4baeb6f30770619b138d84f9044514c2193856';
