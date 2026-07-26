import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/routes.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/auth_gate.dart';
import 'features/dashboard/screens/dashboard_screen.dart';
import 'features/production_lines/providers/production_line_provider.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // ScanScreen/InspectionFormScreen, DashboardScreen, LoginScreen, and
      // AddLineScreen create their own scoped providers at the point of
      // navigation — only app-lifetime state (session, line list) belongs
      // at this root level.
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductionLineProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Quality Inspection',
        theme: AppTheme.light,
        home: const AuthGate(),
        routes: {AppRoutes.dashboard: (_) => const DashboardScreen()},
      ),
    );
  }
}
