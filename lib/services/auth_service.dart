import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kairosv1/models/user_session.dart';

class AuthService {
  static final SupabaseClient _client = Supabase.instance.client;

  /// Login con email y contraseña
  static Future<UserSession> login(String email, String password) async {
    try {
      // 1. Autenticar con Supabase Auth
      final authResponse = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (authResponse.user == null) {
        throw Exception('Error al autenticar usuario');
      }

      // 2. Obtener datos del perfil desde tprofile
      final profileResponse = await _client
          .from('tprofile')
          .select('id, tcompany_id, tbranch_id, role')
          .eq('id', authResponse.user!.id)
          .single();

      // 3. Crear sesión de usuario
      return UserSession(
        userId: authResponse.user!.id,
        companyId: profileResponse['tcompany_id'] as int,
        branchId: profileResponse['tbranch_id'] as int,
        role: profileResponse['role'] as String,
        email: authResponse.user!.email,
      );
    } catch (e) {
      print('Error en login: $e');
      throw Exception('Error al iniciar sesión: $e');
    }
  }

  /// Logout
  static Future<void> logout() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      print('Error en logout: $e');
      throw Exception('Error al cerrar sesión: $e');
    }
  }

  /// Verificar si hay sesión activa
  static Future<UserSession?> getCurrentSession() async {
    try {
      final session = _client.auth.currentSession;
      if (session == null) return null;

      final user = _client.auth.currentUser;
      if (user == null) return null;

      // Obtener perfil
      final profileResponse = await _client
          .from('tprofile')
          .select('id, tcompany_id, tbranch_id, role')
          .eq('id', user.id)
          .single();

      return UserSession(
        userId: user.id,
        companyId: profileResponse['tcompany_id'] as int,
        branchId: profileResponse['tbranch_id'] as int,
        role: profileResponse['role'] as String,
        email: user.email,
      );
    } catch (e) {
      print('Error obteniendo sesión actual: $e');
      return null;
    }
  }
}
