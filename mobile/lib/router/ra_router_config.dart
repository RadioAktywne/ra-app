import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:radioaktywne/components/ra_navigation_shell.dart';
import 'package:radioaktywne/extensions/themes.dart';
import 'package:radioaktywne/main.dart';
import 'package:radioaktywne/pages/about_us_page.dart';
import 'package:radioaktywne/pages/article_page.dart';
import 'package:radioaktywne/pages/articles_page.dart';
import 'package:radioaktywne/pages/broadcast_page.dart';
import 'package:radioaktywne/pages/broadcasts_page.dart';
import 'package:radioaktywne/pages/plyta_tygodnia_page.dart';
import 'package:radioaktywne/pages/radio_people_page.dart';
import 'package:radioaktywne/pages/radio_person_page.dart';
import 'package:radioaktywne/pages/ramowka_page.dart';
import 'package:radioaktywne/pages/recording_page.dart';
import 'package:radioaktywne/pages/recordings_page.dart';
import 'package:radioaktywne/router/ra_routes.dart';

final raRouter = GoRouter(
  initialLocation: RaRoutes.home,
  routes: [
    ShellRoute(
      routes: [
        GoRoute(
          path: RaRoutes.home,
          builder: (context, state) => const MainPage(),
        ),
        GoRoute(
          path: RaRoutes.albumOfTheWeek,
          builder: (context, state) => const PlytaTygodniaPage(),
        ),
        GoRoute(
          path: RaRoutes.recordings,
          builder: (context, state) => const RecordingsPage(),
        ),
        GoRoute(
          path: RaRoutes.recording,
          builder: (context, state) =>
              RecordingPage(id: int.parse(state.pathParameters['id']!)),
        ),
        GoRoute(
          path: RaRoutes.articles,
          builder: (context, state) => const ArticlesPage(),
        ),
        GoRoute(
          path: RaRoutes.article,
          builder: (context, state) =>
              ArticlePage(id: int.parse(state.pathParameters['id']!)),
        ),
        GoRoute(
          path: RaRoutes.ramowka,
          builder: (context, state) => const RamowkaPage(),
        ),
        GoRoute(
          path: RaRoutes.broadcasts,
          builder: (context, state) => const BroadcastsPage(),
        ),
        GoRoute(
          path: RaRoutes.broadcast,
          builder: (context, state) =>
              BroadcastPage(id: int.parse(state.pathParameters['id']!)),
        ),
        GoRoute(
          path: RaRoutes.about,
          builder: (context, state) => const AboutUsPage(),
        ),
        GoRoute(
          path: RaRoutes.radioPeople,
          builder: (context, state) => const RadioPeoplePage(),
        ),
        GoRoute(
          path: RaRoutes.radioPerson,
          builder: (context, state) =>
              RadioPersonPage(id: int.parse(state.pathParameters['id']!)),
        ),
        GoRoute(
          path: RaRoutes.ramowka,
          builder: (context, state) => const RamowkaPage(),
        ),
      ],
      builder: (context, state, child) =>
          RaNavigationShell(state: state, child: child),
    ),
  ],
);

/// Mock page for testing
class _DummyPage extends StatelessWidget {
  const _DummyPage({
    required this.name,
  });

  final String name;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Page `$name` doesn't (yet) exist...",
            style: context.textStyles.textMediumGreen,
          ),
          TextButton(
            onPressed: () => context.go(RaRoutes.home),
            child: Text(
              'Home',
              style: context.textStyles.textMediumGreen.copyWith(
                decoration: TextDecoration.underline,
                decorationColor: context.colors.highlightGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
