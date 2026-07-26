import 'package:flutter/material.dart';
import '../data/app_user.dart';

class LoginFormProvider extends ChangeNotifier {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _obscurePassword = true;
  UserRole _selectedRole = UserRole.inspector;

  bool get obscurePassword => _obscurePassword;
  UserRole get selectedRole => _selectedRole;

  void toggleObscurePassword() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void setSelectedRole(UserRole role) {
    _selectedRole = role;
    notifyListeners();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
