import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:khipu/controllers/auth_controller.dart'; 

// --- Importar tus 5 Vistas de Pestañas ---
// Usando los nombres de archivo que tienes en tu estructura:
import 'package:khipu/views/tabs/dashboard.dart'; 
import 'package:khipu/views/tabs/group_tab.dart';
import 'package:khipu/views/tabs/chat_tab.dart';
import 'package:khipu/views/tabs/profile_tab.dart';
import 'package:khipu/views/tabs/registro_tab.dart'; // Asumiendo que es una sección principal (ej. Historial)

class MainMenu extends StatefulWidget {
  // Renombramos a 'MainMenu' para reflejar su rol como contenedor de pestañas.
  const MainMenu({super.key});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  int _selectedIndex = 0;

  // 1. Mapeo de las 5 Vistas de Pestañas (Screens)
  // **Asegúrate que el orden aquí coincida con el orden en el BottomNavigationBar**
  static final List<Widget> _widgetOptions = <Widget>[
    const ChatScreen(),    // 1. Dashboard / Resumen Principal
    const GroupScreen(),   // 2. Grupos
    const DashboardScreen(),    // 3. Chat / Mensajes
    const PerfilScreen(), // 4. Perfil / Ajustes
    const RegistroScreen(),// 5. Historial / Registro (Registro_tab)
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Lógica del Logout
  void _handleLogout() async {
    final authController = Provider.of<AuthController>(context, listen: false);
    await authController.logout(); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getAppBarTitle(_selectedIndex)),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          // Botón de Cerrar Sesión
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Cerrar Sesión',
          ),
        ],
      ),
      
      // Contenido principal: La vista seleccionada del arreglo _widgetOptions
      body: _widgetOptions.elementAt(_selectedIndex),

      // 2. Barra de Navegación Inferior con 5 Secciones
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Menú',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group),
            label: 'Grupos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history), // Icono de historial/registro
            label: 'Registro',
          ),
        ],
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed, // Importante para 5 items
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }

  // Función para cambiar el título de la AppBar según la pestaña
  String _getAppBarTitle(int index) {
    switch (index) {
      case 0: return 'Khipu: Resumen';
      case 1: return 'Khipu: Grupos';
      case 2: return 'Khipu: Chat';
      case 3: return 'Khipu: Perfil';
      case 4: return 'Khipu: Historial';
      default: return 'Khipu';
    }
  }
}