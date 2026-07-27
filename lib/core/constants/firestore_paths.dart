/// Collection path strings, kept in one place so a rename never means
/// grepping the whole codebase.
class FirestorePaths {
  FirestorePaths._();

  static const String productionLines = 'production_lines';
  static const String inspections = 'inspections';
  static const String alerts = 'alerts';
  static const String users = 'users'; // uid -> { email, role }
}
