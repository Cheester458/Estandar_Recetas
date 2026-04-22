import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:recetas/recetas_page/receta_detail_page.dart';

class RecetasService {
  static const String _key = 'recetas_data';

  static Future<List<Receta>> cargarRecetas() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    if (data == null) return [];

    try {
      final List<dynamic> jsonList = json.decode(data);
      return jsonList.map((json) => Receta.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> guardarRecetas(List<Receta> recetas) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonData = json.encode(recetas.map((r) => r.toJson()).toList());
    await prefs.setString(_key, jsonData);
  }

  static Future<void> agregarReceta(Receta receta) async {
    final recetas = await cargarRecetas();
    recetas.add(receta);
    await guardarRecetas(recetas);
  }

  static Future<void> actualizarReceta(Receta recetaAntigua, Receta recetaNueva) async {
    final recetas = await cargarRecetas();
    final index = recetas.indexWhere((r) => r.nombre == recetaAntigua.nombre && r.cantidadPersonas == recetaAntigua.cantidadPersonas);
    if (index != -1) {
      recetas[index] = recetaNueva;
      await guardarRecetas(recetas);
    }
  }
}
