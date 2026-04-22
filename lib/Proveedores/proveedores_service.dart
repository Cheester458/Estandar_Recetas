import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Proveedor {
  final String nombre;
  final List<Producto> productos;

  Proveedor({
    required this.nombre,
    required this.productos,
  });

  Map<String, dynamic> toJson() => {
    'nombre': nombre,
    'productos': productos.map((p) => p.toJson()).toList(),
  };

  factory Proveedor.fromJson(Map<String, dynamic> json) => Proveedor(
    nombre: json['nombre'],
    productos: (json['productos'] as List<dynamic>?)
        ?.map((p) => Producto.fromJson(p as Map<String, dynamic>))
        .toList() ?? [],
  );
}

class Producto {
  final String nombre;
  final double precio;
  final String unidad;

  Producto({
    required this.nombre,
    required this.precio,
    required this.unidad,
  });

  Map<String, dynamic> toJson() => {
    'nombre': nombre,
    'precio': precio,
    'unidad': unidad,
  };

  factory Producto.fromJson(Map<String, dynamic> json) => Producto(
    nombre: json['nombre'],
    precio: (json['precio'] as num).toDouble(),
    unidad: json['unidad'],
  );
}

class ProveedoresService {
  static const String _key = 'proveedores_data';

  static Future<List<Proveedor>> cargarProveedores() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data == null) return [];

    try {
      final List<dynamic> jsonList = json.decode(data);
      return jsonList.map((json) => Proveedor.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> guardarProveedores(List<Proveedor> proveedores) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonData = json.encode(proveedores.map((p) => p.toJson()).toList());
    await prefs.setString(_key, jsonData);
  }

  static Future<void> agregarProveedor(String nombre) async {
    final proveedores = await cargarProveedores();
    proveedores.add(Proveedor(nombre: nombre, productos: []));
    await guardarProveedores(proveedores);
  }

  static Future<void> agregarProducto(String nombreProveedor, Producto producto) async {
    final proveedores = await cargarProveedores();
    final index = proveedores.indexWhere((p) => p.nombre == nombreProveedor);
    if (index != -1) {
      proveedores[index].productos.add(producto);
      await guardarProveedores(proveedores);
    }
  }

  static Future<void> eliminarProveedor(String nombre) async {
    final proveedores = await cargarProveedores();
    proveedores.removeWhere((p) => p.nombre == nombre);
    await guardarProveedores(proveedores);
  }

  static Future<void> eliminarProducto(String nombreProveedor, String nombreProducto) async {
    final proveedores = await cargarProveedores();
    final index = proveedores.indexWhere((p) => p.nombre == nombreProveedor);
    if (index != -1) {
      proveedores[index].productos.removeWhere((p) => p.nombre == nombreProducto);
      await guardarProveedores(proveedores);
    }
  }

  static Future<void> editarProducto(String nombreProveedor, String nombreProductoAntiguo, Producto productoNuevo) async {
    final proveedores = await cargarProveedores();
    final index = proveedores.indexWhere((p) => p.nombre == nombreProveedor);
    if (index != -1) {
      final productoIndex = proveedores[index].productos.indexWhere((p) => p.nombre == nombreProductoAntiguo);
      if (productoIndex != -1) {
        proveedores[index].productos[productoIndex] = productoNuevo;
        await guardarProveedores(proveedores);
      }
    }
  }
}
