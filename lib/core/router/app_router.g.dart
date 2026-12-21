// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [$homeRoute];

RouteBase get $homeRoute => GoRouteData.$route(
  path: '/',
  hasOverriddenOnExit: false,
  factory: $HomeRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'calculation/:calculationId',
      hasOverriddenOnExit: false,
      factory: $CalculationDetailRoute._fromState,
      routes: [
        GoRouteData.$route(
          path: 'entry',
          hasOverriddenOnExit: false,
          factory: $EntryFormRoute._fromState,
        ),
        GoRouteData.$route(
          path: 'schedule',
          hasOverriddenOnExit: false,
          factory: $ScheduleRoute._fromState,
        ),
      ],
    ),
  ],
);

mixin $HomeRoute on GoRouteData {
  static HomeRoute _fromState(GoRouterState state) => const HomeRoute();

  @override
  String get location => GoRouteData.$location('/');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $CalculationDetailRoute on GoRouteData {
  static CalculationDetailRoute _fromState(GoRouterState state) =>
      CalculationDetailRoute(
        calculationId: state.pathParameters['calculationId']!,
      );

  CalculationDetailRoute get _self => this as CalculationDetailRoute;

  @override
  String get location => GoRouteData.$location(
    '/calculation/${Uri.encodeComponent(_self.calculationId)}',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $EntryFormRoute on GoRouteData {
  static EntryFormRoute _fromState(GoRouterState state) => EntryFormRoute(
    calculationId: state.pathParameters['calculationId']!,
    entryId: state.uri.queryParameters['entry-id'],
  );

  EntryFormRoute get _self => this as EntryFormRoute;

  @override
  String get location => GoRouteData.$location(
    '/calculation/${Uri.encodeComponent(_self.calculationId)}/entry',
    queryParams: {if (_self.entryId != null) 'entry-id': _self.entryId},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ScheduleRoute on GoRouteData {
  static ScheduleRoute _fromState(GoRouterState state) =>
      ScheduleRoute(calculationId: state.pathParameters['calculationId']!);

  ScheduleRoute get _self => this as ScheduleRoute;

  @override
  String get location => GoRouteData.$location(
    '/calculation/${Uri.encodeComponent(_self.calculationId)}/schedule',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'ce8a02345f9313588375009aeaf655f5b87b6a85';
