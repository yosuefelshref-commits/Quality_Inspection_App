/// Named route constants. ScanScreen is reached directly via AuthGate after
/// sign-in — it's the app's home screen, no separate line-selection screen.
/// Scan/inspection form/trends/add-line are pushed directly with
/// MaterialPageRoute (they need constructor args), so only `dashboard` is
/// registered in MaterialApp's routes map.
class AppRoutes {
  AppRoutes._();

  static const String dashboard = '/dashboard';
}
