import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:recetas/Proveedores/proveedores_service.dart';
import 'package:recetas/seleccionar_ingrediente_page.dart';
import 'package:recetas/services/recetas_service.dart'; // nuevo servicio
import 'package:recetas/Formatos/formatos_service.dart';

class Receta {
  final String nombre;
  final int cantidadPersonas; // Cambiado de tiempoPreparacion
  final List<Ingrediente> ingredientes;

  Receta({
    required this.nombre,
    required this.cantidadPersonas,
    required this.ingredientes,
  });

  Map<String, dynamic> toJson() => {
    'nombre': nombre,
    'cantidadPersonas': cantidadPersonas, // Cambiado de tiempoPreparacion
    'ingredientes': ingredientes.map((i) => i.toJson()).toList(),
  };

  factory Receta.fromJson(Map<String, dynamic> json) => Receta(
    nombre: json['nombre'],
    cantidadPersonas: json['cantidadPersonas'] ?? json['tiempoPreparacion'] ?? 1, // Compatibilidad con datos antiguos
    ingredientes: (json['ingredientes'] as List<dynamic>?)
        ?.map((i) => Ingrediente.fromJson(i as Map<String, dynamic>))
        .toList() ?? [],
  );
}

class Ingrediente {
  final String nombreProducto;
  final String nombreProveedor;
  final double cantidad;
  final String unidad;
  final double costoArticulo; // nuevo campo

  Ingrediente({
    required this.nombreProducto,
    required this.nombreProveedor,
    required this.cantidad,
    required this.unidad,
    required this.costoArticulo,
  });

  Map<String, dynamic> toJson() => {
    'nombreProducto': nombreProducto,
    'nombreProveedor': nombreProveedor,
    'cantidad': cantidad,
    'unidad': unidad,
    'costoArticulo': costoArticulo,
  };

  factory Ingrediente.fromJson(Map<String, dynamic> json) => Ingrediente(
    nombreProducto: json['nombreProducto'],
    nombreProveedor: json['nombreProveedor'],
    cantidad: (json['cantidad'] as num).toDouble(),
    unidad: json['unidad'],
    costoArticulo: json['costoArticulo'] != null ? (json['costoArticulo'] as num).toDouble() : 0.0,
  );
}

class RecetaDetailPage extends StatefulWidget {
  final Receta? receta; // Receta opcional para editar

  const RecetaDetailPage({super.key, this.receta});

  @override
  State<RecetaDetailPage> createState() => _RecetaDetailPageState();
}

class _RecetaDetailPageState extends State<RecetaDetailPage> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _personasController = TextEditingController(); // Cambiado de _tiempoController
  int? _cantidadPersonasGuardada; // Para almacenar el valor guardado

  List<Ingrediente> _ingredientes = [];
  List<Proveedor> _proveedores = [];

  @override
  void initState() {
    super.initState();
    _cargarProveedores();

    // Si hay una receta, cargar sus datos
    if (widget.receta != null) {
      _cargarDatosReceta(widget.receta!);
    }
  }

  Future<void> _cargarProveedores() async {
    final proveedores = await ProveedoresService.cargarProveedores();
    setState(() {
      _proveedores = proveedores;
    });
  }

  void _cargarDatosReceta(Receta receta) {
    _nombreController.text = receta.nombre;
    _personasController.text = receta.cantidadPersonas.toString();
    _cantidadPersonasGuardada = receta.cantidadPersonas; // Inicializar el valor guardado
    setState(() {
      _ingredientes = receta.ingredientes;
    });
  }

  void _agregarIngrediente() async {
    if (_proveedores.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay proveedores disponibles')),
      );
      return;
    }

    // Abrir selector pasando callback para que agregue el ingrediente directamente
    final page = SeleccionarIngredientePage(
      onIngredienteAdded: (ingrediente) {
        setState(() {
          _ingredientes.add(ingrediente);
        });
      },
    );

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  void _eliminarIngrediente(int index) {
    setState(() {
      _ingredientes.removeAt(index);
    });
  }

  void _editarIngrediente(int index) async {
    if (_proveedores.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay proveedores disponibles')),
      );
      return;
    }

    // Abrir selector con el ingrediente actual para editar
    final page = SeleccionarIngredientePage(
      ingredienteExistente: _ingredientes[index],
      onIngredienteAdded: (ingrediente) {
        setState(() {
          _ingredientes[index] = ingrediente;
        });
      },
    );

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  double _costoTotal() {
    return _ingredientes.fold(0.0, (sum, i) => sum + (i.costoArticulo));
  }

  double _costoConMargenError() {
    final costoTotal = _costoTotal();
    return costoTotal + (costoTotal * FormatosService.margenError / 100);
  }

  double _costoPorPorcion() {
    if (_cantidadPersonasGuardada == null || _cantidadPersonasGuardada == 0) {
      return 0.0;
    }
    final costoConMargen = _costoConMargenError();
    return costoConMargen / _cantidadPersonasGuardada!;
  }

  double _precioPotencialVenta() {
    final costoPorPorcion = _costoPorPorcion();
    if (costoPorPorcion == 0.0) {
      return 0.0;
    }
    return costoPorPorcion / (FormatosService.costoMateriaPrima / 100);
  }

  void _guardarReceta() async {
    if (_formKey.currentState!.validate() && _ingredientes.isNotEmpty) {
      final receta = Receta(
        nombre: _nombreController.text,
        cantidadPersonas: int.tryParse(_personasController.text) ?? 0,
        ingredientes: _ingredientes,
      );

      if (widget.receta != null) {
        // Actualizar receta existente
        await RecetasService.actualizarReceta(widget.receta!, receta);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Receta actualizada exitosamente')),
          );
        }
      } else {
        // Crear nueva receta
        await RecetasService.agregarReceta(receta);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Receta guardada exitosamente')),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } else if (_ingredientes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agrega al menos un ingrediente')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.receta != null;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Receta' : 'Nueva Receta'),
        actions: [
          TextButton(
            onPressed: _guardarReceta,
            child: Text(
              isEditing ? 'Actualizar' : 'Guardar',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Nombre de la receta
            TextFormField(
              controller: _nombreController,
              decoration: const InputDecoration(
                labelText: 'Nombre de la receta',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa el nombre de la receta';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Cantidad de personas
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _personasController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Cantidad de personas',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingresa la cantidad de personas';
                      }
                      final cantidad = int.tryParse(value);
                      if (cantidad == null || cantidad <= 0) {
                        return 'Ingresa una cantidad válida';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    final cantidad = int.tryParse(_personasController.text);
                    if (cantidad != null && cantidad > 0) {
                      setState(() {
                        _cantidadPersonasGuardada = cantidad;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Cantidad de personas guardada: $cantidad')),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Ingresa una cantidad válida')),
                      );
                    }
                  },
                  child: const Text('Guardar'),
                ),
              ],
            ),
            if (_cantidadPersonasGuardada != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Cantidad guardada: $_cantidadPersonasGuardada personas',
                  style: const TextStyle(color: Colors.green, fontSize: 12),
                ),
              ),
            const SizedBox(height: 24),

            // Sección de ingredientes
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ingredientes',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                FilledButton.icon(
                  onPressed: _agregarIngrediente,
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Lista de ingredientes
            if (_ingredientes.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'No hay ingredientes agregados',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _ingredientes.length,
                itemBuilder: (context, index) {
                  final ingrediente = _ingredientes[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.restaurant),
                      title: Text(ingrediente.nombreProducto),
                      subtitle: Text(
                        '${ingrediente.cantidad} ${ingrediente.unidad} - ${ingrediente.nombreProveedor} • \$${ingrediente.costoArticulo.toStringAsFixed(2)}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _editarIngrediente(index),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _eliminarIngrediente(index),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 200), // espacio para el bottom bar ampliado
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Costo total de artículos
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Costo total artículos:', style: TextStyle(fontSize: 14)),
                  Text('\$${_costoTotal().toStringAsFixed(2)}', style: const TextStyle(fontSize: 14)),
                ],
              ),
              const SizedBox(height: 4),
              
              // Costo con margen de error
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Con margen error o Var. (${FormatosService.margenError.toStringAsFixed(0)}%):', style: const TextStyle(fontSize: 14)),
                  Text('\$${_costoConMargenError().toStringAsFixed(2)}', style: const TextStyle(fontSize: 14)),
                ],
              ),
              const SizedBox(height: 4),
              
              // Costo por porción (solo si hay cantidad guardada)
              if (_cantidadPersonasGuardada != null && _cantidadPersonasGuardada! > 0)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Costo por porción (${_cantidadPersonasGuardada} pers.):', style: const TextStyle(fontSize: 14)),
                    Text('\$${_costoPorPorcion().toStringAsFixed(2)}', style: const TextStyle(fontSize: 14)),
                  ],
                ),
              if (_cantidadPersonasGuardada != null && _cantidadPersonasGuardada! > 0)
                const SizedBox(height: 4),
              
              // % CMP
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('% CMP aplicado:', style: TextStyle(fontSize: 14)),
                  Text('${FormatosService.costoMateriaPrima.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 14)),
                ],
              ),
              const SizedBox(height: 8),
              
              // Precio potencial de venta
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Precio Potencial de Venta:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange)),
                    Text('\$${_precioPotencialVenta().toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              // Botón guardar
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _guardarReceta,
                  child: Text(isEditing ? 'Actualizar Receta' : 'Guardar Receta'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _personasController.dispose();
    super.dispose();
  }
}
