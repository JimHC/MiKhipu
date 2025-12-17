import 'package:flutter/material.dart';
import 'package:khipu/services/auth/auth_service.dart';
import 'package:khipu/views/auth/login_screen.dart';
import 'package:khipu/views/auth/verificacionemail_screen.dart';
import 'package:khipu/views/main_menu.dart';
import 'package:provider/provider.dart'; // Necesario para envolver el AuthController
import 'package:supabase_flutter/supabase_flutter.dart';

// --- Imports de tus archivos locales ---
import 'package:khipu/core/config/config.dart'; // Constantes de configuración (URLs/Keys)
import 'package:khipu/controllers/auth_controller.dart'; // Manejo de estado de Auth (isLoading, errores)

// 1. Instancia global del servicio de autenticación.
//    Permite que KhipuApp y otros controladores accedan a los métodos de Supabase.
final AuthService authService = AuthService();

void main() async {
  // Asegura que todos los servicios de Flutter estén inicializados.
  WidgetsFlutterBinding.ensureInitialized();

  // --- Inicialización de Supabase (Configuración Asíncrona) ---
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );

  // 2. Inicia la aplicación con el widget raíz
  runApp(const KhipuApp());
}

class KhipuApp extends StatelessWidget {
  const KhipuApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 3. Proveer el Controlador de Autenticación a todo el árbol de widgets.
    //    Esto permite que LoginView acceda al estado de carga y a los métodos de login.
    return ChangeNotifierProvider(
      create: (_) => AuthController(), // Creamos la instancia del controlador
      child: MaterialApp(
        title: 'Khipu',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.green,
          useMaterial3: true, // Usar Material 3 para un look moderno
        ),

        // 4. El Portero de Seguridad (StreamBuilder) - Decisor de Navegación
        home: StreamBuilder<AuthState>(
          stream: authService.authStateChanges,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final session = snapshot.data?.session;

            // --- LÓGICA DE VERIFICACIÓN DE CORREO ---
            if (session != null) {
              final user = session.user;

              // 1. Verificar si el usuario existe y si el email está confirmado
              //    Supabase usa la propiedad 'emailConfirmedAt' para esta verificación.
              if (user.emailConfirmedAt != null) {
                // Email confirmado: Permitir acceso
                return const MainMenu();
              } else {
                // Sesión activa, pero email NO confirmado: Enviar a la pantalla de espera
                // Necesitarás crear esta vista (ver sección 3)
                return const EmailVerificationScreen();
              }
            }

            // Si no hay sesión, ir al Login
            return const LoginView();
          },
        ),

        // Puedes agregar rutas nombradas aquí si es necesario para navegación interna
        routes: {
          '/menuprincipal': (context) => const MainMenu(),
          // '/registro': (context) => const RegistrationView(), // Ejemplo
        },
      ),
    );
  }
}
