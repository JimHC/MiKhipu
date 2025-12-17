import 'package:flutter/material.dart';
import 'package:khipu/views/auth/crearcuenta_screen.dart';
import 'package:provider/provider.dart';
import 'package:khipu/controllers/auth_controller.dart'; 
// Importa las vistas de Registro y Recuperación para la navegación futura
// import 'registration_view.dart'; // Asume que existe
// import 'recovery_password_view.dart'; // Asume que existe

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    // Controladores locales para los campos de texto
    final TextEditingController emailController = TextEditingController();
    final TextEditingController passwordController = TextEditingController();

    // 1. Acceso al Controlador: Usamos Provider.of (listen: true) para que la vista
    //    se reconstruya cuando cambie el estado (_isLoading, errorMessage).
    final authController = Provider.of<AuthController>(context);

    // 2. Manejo de Errores: Si el controlador tiene un error, lo mostramos como SnackBar.
    if (authController.errorMessage != null) {
      final currentError = authController.errorMessage; // Captura el mensaje
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // 1. Mostrar el AlertDialog
        showDialog(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              title: const Text('Error de Autenticación', style: TextStyle(color: Colors.red)),
              content: Text(currentError!),
              actions: <Widget>[
                TextButton(
                  // 2. Al presionar "Aceptar", limpiamos el estado y cerramos el diálogo
                  onPressed: () {
                    // LIMPIEZA CLAVE: Usar listen: false para llamar el método
                    Provider.of<AuthController>(context, listen: false).clearError();
                    Navigator.of(dialogContext).pop(); // Cerrar el diálogo
                  },
                  child: const Text('Aceptar'),
                ),
              ],
            );
          },
        );
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Khipu'),
        automaticallyImplyLeading: false, // Ocultar el botón de regreso en la raíz
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Inicia Sesión',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Campo de Email
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),

              // Campo de Contraseña
              TextFormField(
                
                controller: passwordController,
                decoration: const InputDecoration(
                  
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 30),

              // 3. Botón de Login (Llama al Controlador)
              ElevatedButton(
                // Se deshabilita el botón si _isLoading es true
                onPressed: authController.isLoading ? null : () {
                  // Llama al método del controlador, no al servicio directamente
                  authController.login(
                    emailController.text.trim(),
                    passwordController.text.trim(),
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  elevation: 5,
                ),
                child: authController.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        'Iniciar Sesión',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
              ),

              const SizedBox(height: 20),
              
              // Enlace de Recuperación de Contraseña (Parte del HU01)
              TextButton(
                onPressed: () {
                  // TODO: Implementar navegación a Password Recovery View
                  // Navigator.of(context).pushNamed('/recovery'); 
                },
                child: const Text('¿Olvidaste tu contraseña?', style: TextStyle(color: Colors.grey)),
              ),
              
             // Enlace a Registro (Parte del HU01)
              TextButton(
                onPressed: () {
                  // Conexión del Login a la vista de Registro
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const CrearcuentaScreen(),
                    ),
                  );
                },
                child: const Text('¿No tienes cuenta? Regístrate aquí', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}