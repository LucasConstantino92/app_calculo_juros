// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interest_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(calculationsLocalRepository)
final calculationsLocalRepositoryProvider =
    CalculationsLocalRepositoryProvider._();

final class CalculationsLocalRepositoryProvider
    extends
        $FunctionalProvider<
          CalculationsLocalRepository,
          CalculationsLocalRepository,
          CalculationsLocalRepository
        >
    with $Provider<CalculationsLocalRepository> {
  CalculationsLocalRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'calculationsLocalRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$calculationsLocalRepositoryHash();

  @$internal
  @override
  $ProviderElement<CalculationsLocalRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CalculationsLocalRepository create(Ref ref) {
    return calculationsLocalRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CalculationsLocalRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CalculationsLocalRepository>(value),
    );
  }
}

String _$calculationsLocalRepositoryHash() =>
    r'7c449f652b2da6fa1b2a8453a7c9d78e861a51f5';

@ProviderFor(CalculationsController)
final calculationsControllerProvider = CalculationsControllerProvider._();

final class CalculationsControllerProvider
    extends
        $AsyncNotifierProvider<CalculationsController, List<SavedCalculation>> {
  CalculationsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'calculationsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$calculationsControllerHash();

  @$internal
  @override
  CalculationsController create() => CalculationsController();
}

String _$calculationsControllerHash() =>
    r'721e431784d690f4c423e841aa5ac43f682df395';

abstract class _$CalculationsController
    extends $AsyncNotifier<List<SavedCalculation>> {
  FutureOr<List<SavedCalculation>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<List<SavedCalculation>>, List<SavedCalculation>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<SavedCalculation>>,
                List<SavedCalculation>
              >,
              AsyncValue<List<SavedCalculation>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(calculationById)
final calculationByIdProvider = CalculationByIdFamily._();

final class CalculationByIdProvider
    extends
        $FunctionalProvider<
          SavedCalculation?,
          SavedCalculation?,
          SavedCalculation?
        >
    with $Provider<SavedCalculation?> {
  CalculationByIdProvider._({
    required CalculationByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'calculationByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$calculationByIdHash();

  @override
  String toString() {
    return r'calculationByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<SavedCalculation?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SavedCalculation? create(Ref ref) {
    final argument = this.argument as String;
    return calculationById(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SavedCalculation? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SavedCalculation?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CalculationByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$calculationByIdHash() => r'f7a9c3ef72ec997d9a1985a27b24d9d523fbccb4';

final class CalculationByIdFamily extends $Family
    with $FunctionalFamilyOverride<SavedCalculation?, String> {
  CalculationByIdFamily._()
    : super(
        retry: null,
        name: r'calculationByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CalculationByIdProvider call(String calculationId) =>
      CalculationByIdProvider._(argument: calculationId, from: this);

  @override
  String toString() => r'calculationByIdProvider';
}

@ProviderFor(calculationResultById)
final calculationResultByIdProvider = CalculationResultByIdFamily._();

final class CalculationResultByIdProvider
    extends
        $FunctionalProvider<
          CalculationResult?,
          CalculationResult?,
          CalculationResult?
        >
    with $Provider<CalculationResult?> {
  CalculationResultByIdProvider._({
    required CalculationResultByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'calculationResultByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$calculationResultByIdHash();

  @override
  String toString() {
    return r'calculationResultByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<CalculationResult?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CalculationResult? create(Ref ref) {
    final argument = this.argument as String;
    return calculationResultById(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CalculationResult? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CalculationResult?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CalculationResultByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$calculationResultByIdHash() =>
    r'5700e0fd57e3a9d43bca646e72c5cb0918e0e15b';

final class CalculationResultByIdFamily extends $Family
    with $FunctionalFamilyOverride<CalculationResult?, String> {
  CalculationResultByIdFamily._()
    : super(
        retry: null,
        name: r'calculationResultByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CalculationResultByIdProvider call(String calculationId) =>
      CalculationResultByIdProvider._(argument: calculationId, from: this);

  @override
  String toString() => r'calculationResultByIdProvider';
}
