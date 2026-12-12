import 'package:flutter/foundation.dart';
import '../data/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();

  String? _adminName;
  String? _errorMessage;
  bool _isLoading = false;

  bool get isLoggedIn => _adminName != null;
  String? get adminName => _adminName;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final name = await _authRepository.loginAdmin(email, password);

    _isLoading = false;
    if (name == null) {
      _errorMessage = 'Invalid email or password';
      notifyListeners();
      return false;
    }

    _adminName = name;
    notifyListeners();
    return true;
  }

  void logout() {
    _adminName = null;
    notifyListeners();
  }
}
