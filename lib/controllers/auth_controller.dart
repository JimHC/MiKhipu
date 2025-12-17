import 'package:flutter/foundation.dart';
import 'package:khipu/main.dart';
import 'package:khipu/services/auth/auth_service.dart';
// Asegúrate de que este path sea correcto

// La clase debe extender ChangeNotifier para notificar a las Vistas sobre cambios.
class AuthController with ChangeNotifier {
  // Utilizamos la instancia global del servicio que definimos en main.dart
  final AuthService _authService = authService; 

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // -----------------------------------------------------------------
  // LÓGICA DE CONEXIÓN (Maneja el estado y llama al Servicio)
  // -----------------------------------------------------------------
void clearError() {
    _errorMessage = null;
    notifyListeners(); // Notifica a los listeners (como LoginView) que el error ha desaparecido.
  }
  Future<void> login(String email, String password) async {
    // 1. Iniciar estado de carga y limpiar errores
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); // Notifica a la Vista para que muestre el spinner

    try {
      // 2. Llamada al servicio (la lógica de negocio)
      await _authService.signIn(
        email: email,
        password: password,
      );
      
      // 3. Éxito: El StreamBuilder en main lo maneja (navega a Dashboard).

    } catch (e) {
      // 4. Manejar Error
      _errorMessage = 'Error: ${e.toString().split(':').last.trim()}';
    } finally {
      // 5. Finalizar estado de carga
      _isLoading = false;
      notifyListeners(); // Notifica a la Vista para ocultar el spinner
    }
  }

  // -----------------------------------------------------------------
  // NUEVO MÉTODO: LOGOUT (Cierra la sesión)
  // -----------------------------------------------------------------

  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); // Muestra el spinner (útil si hay un spinner global o en el botón de logout)

    try {
      // Llama al servicio para cerrar la sesión en Supabase
      await _authService.signOut();
      
      // Éxito: El StreamBuilder en main detectará el cambio y navegará a LoginView.
      
    } catch (e) {
      // Manejar Error de cierre de sesión
      _errorMessage = 'Error al cerrar sesión: ${e.toString().split(':').last.trim()}';
    } finally {
      _isLoading = false;
      notifyListeners(); // Oculta el spinner
    }
  }

  // TODO: Agregar el método register(email, password) aquí
  // TODO: Agregar el método recoverPassword(email) aquí

Future<void> register({
    required String email, 
    required String password,
    required String name, 
    required String lastName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Llama al servicio actualizado
      await _authService.signUpAndSaveUser(
        email: email,
        password: password,
        name: name,
        lastName: lastName,
      );
      
      // Supabase automáticamente loguea al usuario después del registro.
      // El StreamBuilder en main.dart manejará la navegación a MainMenu.

    } catch (e) {
      _errorMessage = 'Error de Registro: ${e.toString().split(':').last.trim()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}