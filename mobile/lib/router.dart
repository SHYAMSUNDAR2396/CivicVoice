import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'providers/app_state.dart';

import 'screens/citizen_complaint_detail.dart';
import 'screens/citizen_home.dart';
import 'screens/confirm.dart';
import 'screens/my_complaints.dart';
import 'screens/official_complaint_detail.dart';
import 'screens/official_dashboard.dart';
import 'screens/report_complaint.dart';
import 'screens/review_details.dart';
import 'screens/role_select.dart';
import 'screens/success.dart';
import 'utils/strings.dart';

/// Official screens ignore the citizen's language toggle: this shadows AppState
/// so that shared widgets (retry, errors) stay English too.
Widget _english(Widget screen) =>
    ChangeNotifierProvider(create: (_) => AppState()..responseLanguage = officialLang, child: screen);

// Routes are nested so that context.go() builds the stack Android back expects.
GoRouter buildRouter() {
  GoRoute route(String path, Widget screen, [List<RouteBase> routes = const []]) =>
      GoRoute(path: path, builder: (_, _) => screen, routes: routes);

  return GoRouter(
    routes: [
      route('/', const RoleSelectScreen(), [
        route('citizen', const CitizenHomeScreen(), [
          route('report', const ReportComplaintScreen(), [
            route('review', const ReviewDetailsScreen(), [route('confirm', const ConfirmScreen())]),
          ]),
          route('success', const SuccessScreen()),
          route('complaints', const MyComplaintsScreen(), [
            GoRoute(
              path: ':id',
              builder: (_, s) => CitizenComplaintDetailScreen(int.parse(s.pathParameters['id']!)),
            ),
          ]),
        ]),
        route('official', _english(const OfficialDashboardScreen()), [
          GoRoute(
            path: 'complaints/:id',
            builder: (_, s) => _english(OfficialComplaintDetailScreen(int.parse(s.pathParameters['id']!))),
          ),
        ]),
      ]),
    ],
  );
}
