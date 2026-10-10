import 'package:flutter/material.dart';
import '../../domain/entities/user_role.dart';

/// Provider for managing the current demo user role across FurniFlow AI modules.
class UserRoleProvider extends ChangeNotifier {
  UserRole _currentRole = UserRole.factoryManager;

  UserRole get currentRole => _currentRole;

  void setRole(UserRole role) {
    if (_currentRole != role) {
      _currentRole = role;
      notifyListeners();
    }
  }
}
