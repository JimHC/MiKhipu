import 'package:supabase_flutter/supabase_flutter.dart';

// Obtener la instancia del cliente Supabase para fácil acceso
// (Asume que Supabase se inicializó en main.dart)
final SupabaseClient supabase = Supabase.instance.client;

class AuthService {
  // ----------------------------------------------------
  // 1. STREAM DE ESTADO (Para el Portero de main.dart)
  // ----------------------------------------------------

  /// Proporciona un stream de los cambios de estado de autenticación.
  Stream<AuthState> get authStateChanges => supabase.auth.onAuthStateChange;

  // ----------------------------------------------------
  // 2. LOGIN (Inicio de Sesión)
  // ----------------------------------------------------

  /// Intenta iniciar sesión con email y contraseña.
  Future<void> signIn({required String email, required String password}) async {
    try {
      await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      // Nota: No necesitamos manejar la navegación aquí; el StreamBuilder en main.dart lo hará.
    } on AuthException catch (error) {
      // Manejar errores específicos de Supabase Auth (ej. credenciales inválidas)
      throw Exception(error.message);
    } catch (e) {
      // Manejar otros errores
      throw Exception('Ocurrió un error desconocido durante el inicio de sesión.');
    }
  }

  // ----------------------------------------------------
  // 3. REGISTRO (Nueva Cuenta)
  // ----------------------------------------------------

 // 3. REGISTRO (Nueva Cuenta) - Actualizado para guardar datos adicionales
Future<void> signUpAndSaveUser({
    required String email, 
    required String password,
    required String name, 
    required String lastName,
  }) async {
    try {
      // 1. REGISTRO EN SUPABASE AUTH
      // Esto crea la cuenta de usuario y le asigna un UUID.
      final AuthResponse response = await supabase.auth.signUp(
        email: email,
        password: password,
        // Si tienes metadata inicial, puedes incluirla aquí:
        // data: {'full_name': '$name $lastName'}, 
      );

      final user = response.user;

      if (user == null) {
        // Esto puede ocurrir si el registro falla por política o configuración.
        throw Exception("Error de autenticación: Usuario nulo después del registro.");
      }

      // 2. INSERCIÓN EN LA TABLA PERSONALIZADA (TABLA USUARIO)
      // Usamos el 'user.id' (UUID) como la clave primaria 'id_user'.
      await supabase.from('tabla_usuario').insert({
        'id_user': user.id, // El UUID generado es insertado aquí (tipo UUID)
        'user_name': name,
        'user_lastname': lastName,
        'user_correo': email,
      });
      
      // Si todo es exitoso, el usuario ahora existe en Auth y en tabla_usuario.
      print('Registro exitoso para el usuario: ${user.id}');

    } on AuthException catch (error) {
      // Maneja errores específicos de Supabase Auth (ej: email ya existe, contraseña débil).
      throw Exception('Error de Autenticación: ${error.message}');
      
    } on PostgrestException catch (error) {
      // *** CAPTURA CLAVE ***: Captura errores de la base de datos 
      // (ej: RLS bloqueando la inserción, llave duplicada, NOT NULL violada).
      // El mensaje de error de Postgrest será mucho más informativo que 'null'.
      throw Exception('Error de Base de Datos: ${error.message}');

    } catch (e) {
      // Manejar otros errores (ej: fallo de conexión, error inesperado).
      throw Exception('Ocurrió un error inesperado durante el registro: $e');
    }
  }

  // ----------------------------------------------------
  // 4. LOGOUT (Cerrar Sesión)
  // ----------------------------------------------------

  /// Cierra la sesión activa del usuario.
  Future<void> signOut() async {
    try {
      await supabase.auth.signOut();
    } on AuthException catch (error) {
      throw Exception(error.message);
    } catch (e) {
      throw Exception('Ocurrió un error al cerrar la sesión.');
    }
  }

  // ----------------------------------------------------
  // 5. RECUPERACIÓN DE CONTRASEÑA (Password Recovery)
  // ----------------------------------------------------

  /// Envía un enlace de restablecimiento de contraseña al email del usuario.
  Future<void> recoverPassword({required String email}) async {
    try {
      await supabase.auth.resetPasswordForEmail(email);
      // Nota: Supabase enviará el correo con el enlace de restablecimiento.
    } on AuthException catch (error) {
      throw Exception(error.message);
    } catch (e) {
      throw Exception('Ocurrió un error al intentar recuperar la contraseña.');
    }
  }
}