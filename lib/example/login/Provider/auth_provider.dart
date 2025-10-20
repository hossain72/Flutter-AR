import 'package:flutter/material.dart';

enum LoginState {
  initial,
  emailEntered,
  passwordEntered,
  loginComplete
}

class AuthProvider extends ChangeNotifier {
  LoginState _loginState = LoginState.initial;
  String _email = '';
  String _password = '';
  bool _isPasswordVisible = false;

  LoginState get loginState => _loginState;
  String get email => _email;
  String get password => _password;
  bool get isPasswordVisible => _isPasswordVisible;

  void setEmail(String email) {
    _email = email;
    if (email.isNotEmpty && _loginState == LoginState.initial) {
      _loginState = LoginState.emailEntered;
    }
    notifyListeners();
  }

  void setPassword(String password) {
    _password = password;
    if (password.isNotEmpty && _loginState == LoginState.emailEntered) {
      _loginState = LoginState.passwordEntered;
    }
    notifyListeners();
  }

  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  void login() {
    // Here you would typically handle the actual login logic
    _loginState = LoginState.loginComplete;
    notifyListeners();
  }

  void resetState() {
    _loginState = LoginState.initial;
    _email = '';
    _password = '';
    _isPasswordVisible = false;
    notifyListeners();
  }
}
