import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FormatosService {
  static const String _keyMargenError = 'margen_error';
  static const String _keyCostoMateriaPrima = 'costo_materia_prima';
  static const String _keyIva = 'iva';

  // Valores por defecto
  static const double _defaultMargenError = 10.0;
  static const double _defaultCostoMateriaPrima = 30.0;
  static const double _defaultIva = 16.0;

  // Variables globales
  static double margenError = _defaultMargenError;
  static double costoMateriaPrima = _defaultCostoMateriaPrima;
  static double iva = _defaultIva;

  // Cargar valores desde SharedPreferences
  static Future<void> cargarValores() async {
    final prefs = await SharedPreferences.getInstance();
    margenError = prefs.getDouble(_keyMargenError) ?? _defaultMargenError;
    costoMateriaPrima = prefs.getDouble(_keyCostoMateriaPrima) ?? _defaultCostoMateriaPrima;
    iva = prefs.getDouble(_keyIva) ?? _defaultIva;
  }

  // Guardar valores en SharedPreferences
  static Future<void> guardarValores() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyMargenError, margenError);
    await prefs.setDouble(_keyCostoMateriaPrima, costoMateriaPrima);
    await prefs.setDouble(_keyIva, iva);
  }

  // Métodos para actualizar valores individuales
  static Future<void> actualizarMargenError(double valor) async {
    margenError = valor;
    await guardarValores();
  }

  static Future<void> actualizarCostoMateriaPrima(double valor) async {
    costoMateriaPrima = valor;
    await guardarValores();
  }

  // IVA es constante, pero lo incluimos por completitud
  static Future<void> actualizarIva(double valor) async {
    iva = valor;
    await guardarValores();
  }

  // Método para calcular costo total de preparación
  static double calcularCostoTotalPreparacion(double costoArticulos) {
    // Costo Total = costo de artículos + (costo de artículos * margen de error / 100)
    double margenAdicional = costoArticulos * (margenError / 100);
    return costoArticulos + margenAdicional;
  }
}
