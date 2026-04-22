import 'package:flutter/material.dart';
import 'package:recetas/Proveedores/proveedores_detalle_page.dart';
import 'package:recetas/Proveedores/proveedores_service.dart';

class ProveedoresPage extends StatefulWidget {
  const ProveedoresPage({super.key});

  @override
  State<ProveedoresPage> createState() => _ProveedoresPageState();
}

class _ProveedoresPageState extends State<ProveedoresPage> {
  List<Proveedor> proveedores = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _cargarProveedores();
  }

  Future<void> _cargarProveedores() async {
    setState(() {
      _isLoading = true;
    });
    final data = await ProveedoresService.cargarProveedores();
    setState(() {
      proveedores = data;
      _isLoading = false;
    });
  }

  void agregarProveedor() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Nuevo proveedor"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: "Nombre del proveedor",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            FilledButton(
              onPressed: () async {
                if (controller.text.trim().isNotEmpty) {
                  // Verificar si el proveedor ya existe
                  if (proveedores.any((p) => p.nombre.toLowerCase() == controller.text.trim().toLowerCase())) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Este proveedor ya existe')),
                    );
                    return;
                  }

                  await ProveedoresService.agregarProveedor(controller.text.trim());
                  await _cargarProveedores(); // Recargar la lista
                }
                Navigator.pop(context);
              },
              child: const Text("Guardar"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (proveedores.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("No hay proveedores aún"),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: agregarProveedor,
              icon: const Icon(Icons.add),
              label: const Text("Agregar Proveedor"),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        ListView.builder(
          itemCount: proveedores.length,
          itemBuilder: (context, index) {
            final proveedor = proveedores[index];
            final cantidadProductos = proveedor.productos.length;
            return ListTile(
              leading: const Icon(Icons.store),
              title: Text(proveedor.nombre),
              subtitle: Text(
                cantidadProductos == 1 
                  ? '$cantidadProductos artículo'
                  : '$cantidadProductos artículos',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProveedorDetallePage(
                      nombreProveedor: proveedor.nombre,
                    ),
                  ),
                );
              },
            );
          },
        ),
        Positioned(
          bottom: 16,
          right: 16,
          child: FloatingActionButton(
            onPressed: agregarProveedor,
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
