import 'package:flutter/material.dart';
import 'package:recetas/Proveedores/proveedores_page.dart';
import 'package:recetas/Proyectos/proyectos_page.dart';
import 'package:recetas/receta_detail_page.dart';
import 'package:recetas/recetas_page.dart';
import 'package:recetas/Formatos/formatos_page.dart';
import 'package:recetas/Formatos/formatos_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FormatosService.cargarValores();
  runApp(const RecetasApp());
}

class RecetasApp extends StatelessWidget {
  const RecetasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recetas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.light,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;

  // Instancias de las páginas
  late final ProveedoresPage proveedoresPage;
  late final ProyectosPage proyectosPage;
  late final RecetasPage recetasPage;
  late final FormatosPage formatosPage;

  @override
  void initState() {
    super.initState();
    proveedoresPage = const ProveedoresPage();
    proyectosPage = const ProyectosPage();
    recetasPage = const RecetasPage();
    formatosPage = const FormatosPage(); // <- inicializar la página de formatos
  }

  // Función para obtener el título del AppBar según la página
  String _getAppBarTitle() {
    switch (currentIndex) {
      case 0:
        return "Recetas";
      case 1:
        return "Proyectos";
      case 2:
        return "Proveedores";
      case 3:
        return "Formatos";
      default:
        return "Recetas";
    }
  }

  // Función para obtener el body según la página
  Widget _getBody() {
    switch (currentIndex) {
      case 0:
        return recetasPage;
      case 1:
        return const Center(child: Text("Página de Proyectos - Próximamente"));
      case 2:
        return proveedoresPage;
      case 3:
        return formatosPage;
      default:
        return const Center(child: Text("Página no encontrada"));
    }
  }

  // Función para obtener el FAB según la página
  Widget? _getFAB() {
    switch (currentIndex) {
      case 0:
        return null; // La RecetasPage tiene su propio FAB
      case 1:
        return null; // Proyectos no tiene FAB por ahora
      case 2:
        // El FAB de proveedores está dentro del widget ProveedoresPage
        return null;
      case 3:
        return null; // Formatos no tiene FAB por ahora
      default:
        return null;
    }
  }

  // Función para obtener el AppBar según la página
  PreferredSizeWidget? _getAppBar() {
    // Todas las páginas tienen el mismo AppBar con solo el título
    return AppBar(
      title: Text(_getAppBarTitle()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _getAppBar(),
      body: _getBody(),
      floatingActionButton: _getFAB(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Colors.grey[300]!,
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          backgroundColor: Colors.white,
          elevation: 8,
          type: BottomNavigationBarType.fixed,
          onTap: (i) {
            setState(() => currentIndex = i);
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: "Inicio",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.folder),
              label: "Proyectos",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.store),
              label: "Proveedores",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.description),
              label: "Formatos",
            ),
          ],
        ),
      ),
    );
  }
}
