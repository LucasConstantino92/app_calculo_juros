// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:juros_app/features/interest/presentation/pages/calculation_detail_page.dart';
import 'package:juros_app/features/interest/presentation/pages/entry_form_page.dart';
import 'package:juros_app/features/interest/presentation/pages/home_page.dart';
import 'package:juros_app/features/interest/presentation/pages/schedule_page.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

@TypedGoRoute<HomeRoute>(
  path: '/',
  routes: [
    TypedGoRoute<CalculationDetailRoute>(
      path: 'calculation/:calculationId',
      routes: [
        TypedGoRoute<EntryFormRoute>(path: 'entry'),
        TypedGoRoute<ScheduleRoute>(path: 'schedule'),
      ],
    ),
  ],
)
class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const HomePage();
  }
}

class CalculationDetailRoute extends GoRouteData with $CalculationDetailRoute {
  const CalculationDetailRoute({required this.calculationId});

  final String calculationId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return CalculationDetailPage(calculationId: calculationId);
  }
}

class EntryFormRoute extends GoRouteData with $EntryFormRoute {
  const EntryFormRoute({required this.calculationId, this.entryId});

  final String calculationId;
  final String? entryId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return EntryFormPage(calculationId: calculationId, entryId: entryId);
  }
}

class ScheduleRoute extends GoRouteData with $ScheduleRoute {
  const ScheduleRoute({required this.calculationId});

  final String calculationId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return SchedulePage(calculationId: calculationId);
  }
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: const HomeRoute().location,
    routes: $appRoutes,
  );
}
