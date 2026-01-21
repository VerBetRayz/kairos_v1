import 'package:flutter/material.dart';
import 'package:kairosv1/models/user_session.dart';

class AuthProvider extends ChangeNotifier {
  UserSession? _userSession;
  bool _isLoading = false;

  UserSession? get userSession => _userSession;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _userSession != null;
  
  // Getters convenientes para acceso rápido
  int? get companyId => _userSession?.companyId;
  int? get branchId => _userSession?.branchId;
  String? get role => _userSession?.role;
  bool get isAdmin => _userSession?.isAdmin ?? false;
  bool get isVendedor => _userSession?.isVendedor ?? false;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void setUserSession(UserSession session) {
    _userSession = session;
    notifyListeners();
  }

  void clearSession() {
    _userSession = null;
    notifyListeners();
  }
}
