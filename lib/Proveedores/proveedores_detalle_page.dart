import 'package:flutter/material.dart';
import 'package:recetas/Proveedores/proveedores_service.dart';

class ProveedorDetallePage extends StatefulWidget {
  final String nombreProveedor;

  const ProveedorDetallePage({
    super.key,
    required this.nombreProveedor,
  });

  @override
  State<ProveedorDetallePage> createState() => _ProveedorDetallePageState();
}

class _ProveedorDetallePageState extends State<ProveedorDetallePage> {
  List<Producto> productos = [];

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  Future<void> _cargarProductos() async {
    final proveedores = await ProveedoresService.cargarProveedores();
    final proveedor = proveedores.firstWhere(
      (p) => p.nombre == widget.nombreProveedor,
      orElse: () => Proveedor(nombre: widget.nombreProveedor, productos: []),
    );
    setState(() {
      productos = proveedor.productos;
    });
  }

  void agregarProducto() {
    final nombreCtrl = TextEditingController();
    final precioCtrl = TextEditingController();
    final unidadCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Agregar producto"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreCtrl,
                decoration: const InputDecoration(
                  labelText: "Nombre del producto",
                ),
              ),
              TextField(
                controller: precioCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Precio",
                ),
              ),
              TextField(
                controller: unidadCtrl,
                decoration: const InputDecoration(
                  labelText: "Unidad de medida (kg, pieza, litro...)",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            FilledButton(
              onPressed: () async {
                if (nombreCtrl.text.isNotEmpty &&
                    precioCtrl.text.isNotEmpty &&
                    unidadCtrl.text.isNotEmpty) {
                  final producto = Producto(
                    nombre: nombreCtrl.text,
                    precio: double.tryParse(precioCtrl.text) ?? 0,
                    unidad: unidadCtrl.text,
                  );
                  await ProveedoresService.agregarProducto(widget.nombreProveedor, producto);
                  await _cargarProductos(); // Recargar la lista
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

  void editarProducto(Producto producto) {
    final nombreCtrl = TextEditingController(text: producto.nombre);
    final precioCtrl = TextEditingController(text: producto.precio.toString());
    final unidadCtrl = TextEditingController(text: producto.unidad);

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Editar producto"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreCtrl,
                decoration: const InputDecoration(
                  labelText: "Nombre del producto",
                ),
              ),
              TextField(
                controller: precioCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Precio (MXN)",
                ),
              ),
              TextField(
                controller: unidadCtrl,
                decoration: const InputDecoration(
                  labelText: "Unidad de medida (kg, pieza, litro...)",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            FilledButton(
              onPressed: () async {
                if (nombreCtrl.text.isNotEmpty &&
                    precioCtrl.text.isNotEmpty &&
                    unidadCtrl.text.isNotEmpty) {
                  final productoNuevo = Producto(
                    nombre: nombreCtrl.text,
                    precio: double.tryParse(precioCtrl.text) ?? 0,
                    unidad: unidadCtrl.text,
                  );
                  await ProveedoresService.editarProducto(widget.nombreProveedor, producto.nombre, productoNuevo);
                  await _cargarProductos(); // Recargar la lista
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

  void eliminarProducto(Producto producto) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Eliminar producto"),
          content: Text("¿Estás seguro de que quieres eliminar '${producto.nombre}'?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            FilledButton(
              onPressed: () async {
                await ProveedoresService.eliminarProducto(widget.nombreProveedor, producto.nombre);
                await _cargarProductos(); // Recargar la lista
                Navigator.pop(context);
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text("Eliminar"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.nombreProveedor),
      ),

      body: productos.isEmpty
          ? const Center(child: Text("No hay productos aún"))
          : ListView.builder(
        itemCount: productos.length,
        itemBuilder: (context, index) {
          final p = productos[index];
          return ListTile(
            leading: const Icon(Icons.shopping_basket),
            title: Text(p.nombre),
            subtitle: Text(
              "Precio: \$${p.precio} — Unidad: ${p.unidad}",
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'editar') {
                  editarProducto(p);
                } else if (value == 'eliminar') {
                  eliminarProducto(p);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'editar',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 8),
                      Text('Editar'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'eliminar',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red, size: 20),
                      SizedBox(width: 8),
                      Text('Eliminar', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: agregarProducto,
        child: const Icon(Icons.add),
      ),
    );
  }
}
