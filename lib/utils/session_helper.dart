import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kairosv1/providers/auth_provider.dart';
import 'package:kairosv1/config/supabase_config.dart';

/// Helper para obtener el companyId y branchId actual del usuario autenticado
class SessionHelper {
  /// Obtiene el companyId del usuario autenticado o el valor por defecto
  static int getCompanyId(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.companyId ?? SupabaseConfig.defaultCompanyId;
  }

  /// Obtiene el branchId del usuario autenticado o el valor por defecto
  static int getBranchId(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.branchId ?? SupabaseConfig.defaultBranchId;
  }

  /// Verifica si el usuario es admin
  static bool isAdmin(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.isAdmin;
  }

  /// Verifica si el usuario es vendedor
  static bool isVendedor(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.isVendedor;
  }
}
