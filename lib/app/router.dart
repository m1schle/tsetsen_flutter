import 'package:go_router/go_router.dart';
import 'package:flutter/widgets.dart';
import 'package:tsetsen_flutter/pages/initial/initial_page.dart';
import 'package:tsetsen_flutter/pages/home/home_page.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      name: 'initial',
      pageBuilder: (context, state) =>
          const NoTransitionPage(child: InitialPage()),
    ),
    GoRoute(
      path: '/home',
      name: 'home',
      pageBuilder: (context, state) =>
          const NoTransitionPage(child: HomePage()),
    ),
  ],
);
