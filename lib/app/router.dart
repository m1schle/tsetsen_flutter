import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tsetsen_flutter/pages/course/course_templates/template_01/page_01.dart';
import 'package:tsetsen_flutter/pages/course/course_templates/template_01/page_02.dart';
import 'package:tsetsen_flutter/pages/course/course_templates/template_01/page_03.dart';
import 'package:tsetsen_flutter/pages/initial/initial_page.dart';
import 'package:tsetsen_flutter/pages/home/home_page.dart';
import 'package:tsetsen_flutter/pages/login/login_page.dart';
import 'package:tsetsen_flutter/pages/login/otp_page.dart';
import 'package:tsetsen_flutter/pages/course/course_show_page.dart';
import 'package:tsetsen_flutter/pages/news/news_page.dart';
import 'package:tsetsen_flutter/pages/news/news_webview.dart';
import 'package:tsetsen_flutter/pages/profile/profile_page.dart';
import 'package:tsetsen_flutter/pages/shell/tab_shell.dart';
import 'package:tsetsen_flutter/pages/course/course_templates/template_01/test_review.dart';
import 'package:tsetsen_flutter/pages/course/course_templates/template_01/page_03.dart' show QuizReviewArgs;

// ---- Navigator keys ----
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _homeShellKey     = GlobalKey<NavigatorState>();
final _examShellKey     = GlobalKey<NavigatorState>();
final _profileShellKey  = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,   // << root navigator
  initialLocation: '/',
  routes: [
    // -------- TABBED AREA (Bottom Navigation) --------
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return TabShell(navigationShell: navigationShell);
      },
      branches: [
        // Branch 0: HOME
        StatefulShellBranch(
          navigatorKey: _homeShellKey,   // << per-branch navigator
          routes: [
            GoRoute(
              path: '/home',
              name: 'home',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: HomePage()),
            ),
          ],
        ),

        // Branch 1: EXAM
        StatefulShellBranch(
          navigatorKey: _examShellKey,
          routes: [
            GoRoute(
              path: '/exam',
              name: 'exam',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: NewsPage()),
            ),
          ],
        ),

        // Branch 2: PROFILE
        StatefulShellBranch(
          navigatorKey: _profileShellKey,
          routes: [
            GoRoute(
              path: '/profile',
              name: 'profile',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: ProfilePage()),
            ),
          ],
        ),
      ],
    ),

    // Non-tab routes on the root navigator
    GoRoute(
      path: '/',
      name: 'initial',
      pageBuilder: (context, state) =>
          const NoTransitionPage(child: InitialPage()),
    ),
    GoRoute(
      path: '/login',
      name: 'login',
      pageBuilder: (context, state) =>
          const NoTransitionPage(child: LoginPage()),
    ),
    GoRoute(
      path: '/otp',
      name: 'otp',
      pageBuilder: (context, state) {
        final phone = state.uri.queryParameters['phone'] ?? '';
        return NoTransitionPage(child: OtpPage(phone: phone));
      },
    ),
    GoRoute(
      path: '/course',
      name: 'course',
      pageBuilder: (context, state) {
        // We pass CourseModel via state.extra
        final extra = state.extra;
        return NoTransitionPage(
          child: CourseShowPage(courseExtra: extra),
        );
      },
    ),

    /// Template_01
    GoRoute(
      path: '/course/template_01/page_01/:id',
      name: 'courseTemplate01Page01',
      pageBuilder: (context, state) {
        final id = state.pathParameters['id']!;
        return NoTransitionPage(
          child: Template01Page01Page(catId: id),
        );
      },
    ),
    GoRoute(
      path: '/course/template_01/page_02/:id',
      name: 'courseTemplate01Page02',
      pageBuilder: (context, state) {
        final id = state.pathParameters['id']!;
        return NoTransitionPage(
          child: Template01Page02Page(catId: id),
        );
      },
    ),
    GoRoute(
      path: '/course/template_01/page_03/:id/:count',
      name: 'courseTemplate01Page03',
      pageBuilder: (context, state) {
        final id = state.pathParameters['id']!;
        final count = state.pathParameters['count']!;
        return NoTransitionPage(
          child: Template01Page03Page(catId: id, count: count),
        );
      },
    ),

    // ---------- REVIEW PAGE (push on ROOT above the shell) ----------
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,     // << ensures it shows above the tabs
      path: TestReviewPage.path,                 // '/quizReview'
      name: TestReviewPage.routeName,            // 'quizReview'
      pageBuilder: (context, state) {
        final args = state.extra as QuizReviewArgs?;
        return NoTransitionPage(
          child: TestReviewPage(args: args),
        );
      },
    ),
    // WebView page
    GoRoute(
      path: '/news/web/:title/:url',
      name: 'newsWebView',
      pageBuilder: (context, state) {
        final title = state.pathParameters['title'] ?? 'News';
        final url   = state.pathParameters['url'] ?? '';
        return NoTransitionPage(
          child: NewsWebViewPage(title: title, url: url),
        );
      },
    ),
  ],
);
