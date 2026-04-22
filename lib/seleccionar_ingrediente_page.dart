import 'package:flutter/material.dart';
import 'package:recetas/Proveedores/proveedores_service.dart';
import 'package:recetas/recetas_page/receta_detail_page.dart';

class SeleccionarIngredientePage extends StatefulWidget {
  final void Function(Ingrediente)? onIngredienteAdded;
  final Ingrediente? ingredienteExistente;

  const SeleccionarIngredientePage({
    super.key, 
    this.onIngredienteAdded,
    this.ingredienteExistente,
  });

  @override
  State<SeleccionarIngredientePage> createState() => _SeleccionarIngredientePageState();
}

class _SeleccionarIngredientePageState extends State<SeleccionarIngredientePage> {
  List<Proveedor> _proveedores = [];
  String? _proveedorSeleccionado;
  Producto? _productoSeleccionado;
  final _cantidadController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarProveedores();

    // Si hay un ingrediente existente, prellenar los campos
    if (widget.ingredienteExistente != null) {
      _proveedorSeleccionado = widget.ingredienteExistente!.nombreProveedor;
      // Para edición, creamos un producto temporal con los datos del ingrediente
      _productoSeleccionado = Producto(
        nombre: widget.ingredienteExistente!.nombreProducto,
        precio: widget.ingredienteExistente!.costoArticulo / widget.ingredienteExistente!.cantidad, // precio unitario
        unidad: widget.ingredienteExistente!.unidad,
      );
      _cantidadController.text = widget.ingredienteExistente!.cantidad.toString();
    }
  }

  Future<void> _cargarProveedores() async {
    final proveedores = await ProveedoresService.cargarProveedores();
    setState(() {
      _proveedores = proveedores;
    });
  }

  void _seleccionarProveedor(String proveedorNombre) {
    setState(() {
      _proveedorSeleccionado = proveedorNombre;
      _productoSeleccionado = null; // Reset producto selection
      _cantidadController.clear();
    });
  }

  void _seleccionarProducto(Producto producto) {
    setState(() {
      _productoSeleccionado = producto;
      _cantidadController.clear();
    });
  }

  void _confirmarSeleccion() {
    if (_productoSeleccionado != null && _cantidadController.text.isNotEmpty) {
      final cantidad = double.tryParse(_cantidadController.text) ?? 0;
      if (cantidad > 0) {
        final costo = cantidad * _productoSeleccionado!.precio;
        final ingrediente = Ingrediente(
          nombreProducto: _productoSeleccionado!.nombre,
          nombreProveedor: _proveedorSeleccionado!,
          cantidad: cantidad,
          unidad: _productoSeleccionado!.unidad,
          costoArticulo: costo,
        );

        // Si se proporcionó un callback, usarlo para guardar directamente en la receta.
        if (widget.onIngredienteAdded != null) {
          widget.onIngredienteAdded!(ingrediente);
          Navigator.pop(context); // cerrar selector (ya se guardó)
        } else {
          // Compatibilidad: devolver el ingrediente al padre para que lo guarde.
          Navigator.pop(context, ingrediente);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('La cantidad debe ser mayor a 0')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un producto e ingresa la cantidad')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.ingredienteExistente != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Ingrediente' : 'Seleccionar Ingrediente'),
        actions: [
          TextButton(
            onPressed: _confirmarSeleccion,
            child: Text(
              isEditing ? 'Actualizar' : 'Agregar',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
      body: _proveedores.isEmpty
          ? const Center(
              child: Text(
                'No hay proveedores disponibles.\nAgrega proveedores primero.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            )
          : Column(
              children: [
                // Sección de selección de proveedor
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.orange[50],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '1. Selecciona un proveedor',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _proveedores.map((proveedor) {
                          final isSelected = _proveedorSeleccionado == proveedor.nombre;
                          return ChoiceChip(
                            label: Text(proveedor.nombre),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) {
                                _seleccionarProveedor(proveedor.nombre);
                              }
                            },
                            selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                            checkmarkColor: Theme.of(context).colorScheme.primary,
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                // Sección de selección de producto
                if (_proveedorSeleccionado != null)
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          color: Colors.orange[50],
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '2. Selecciona un producto',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Proveedor: $_proveedorSeleccionado',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              final proveedor = _proveedores.firstWhere(
                                (p) => p.nombre == _proveedorSeleccionado,
                              );
                              if (proveedor.productos.isEmpty) {
                                return const Center(
                                  child: Text(
                                    'Este proveedor no tiene productos registrados',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                );
                              }
                              return ListView.builder(
                                itemCount: proveedor.productos.length,
                                itemBuilder: (context, index) {
                                  final producto = proveedor.productos[index];
                                  final isSelected = _productoSeleccionado?.nombre == producto.nombre;
                                  return Card(
                                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                    color: isSelected ? Colors.orange[50] : null,
                                    child: ListTile(
                                      leading: Icon(
                                        Icons.inventory,
                                        color: isSelected ? Theme.of(context).colorScheme.primary : null,
                                      ),
                                      title: Text(
                                        producto.nombre,
                                        style: TextStyle(
                                          fontWeight: isSelected ? FontWeight.bold : null,
                                          color: isSelected ? Theme.of(context).colorScheme.primary : null,
                                        ),
                                      ),
                                      subtitle: Text(
                                        'Precio: \$${producto.precio} - Unidad: ${producto.unidad}',
                                        style: TextStyle(
                                          color: isSelected ? Theme.of(context).colorScheme.primary.withOpacity(0.7) : Colors.grey[600],
                                        ),
                                      ),
                                      trailing: isSelected
                                          ? Icon(
                                              Icons.check_circle,
                                              color: Theme.of(context).colorScheme.primary,
                                            )
                                          : null,
                                      onTap: () => _seleccionarProducto(producto),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                // Sección de cantidad
                if (_productoSeleccionado != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: Colors.grey[300]!)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '3. Ingresa la cantidad',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _cantidadController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Cantidad',
                                  hintText: 'Ej: 2.5',
                                  border: const OutlineInputBorder(),
                                  suffixText: _productoSeleccionado?.unidad ?? '',
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            ElevatedButton(
                              onPressed: _confirmarSeleccion,
                              child: const Text('Aceptar'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Producto seleccionado: ${_productoSeleccionado?.nombre ?? ''}\nPrecio unitario: \$${_productoSeleccionado?.precio ?? 0}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    super.dispose();
  }
}
