import 'package:flutter/material.dart';
import 'formatos_service.dart';

class FormatosPage extends StatefulWidget {
  const FormatosPage({super.key});

  @override
  State<FormatosPage> createState() => _FormatosPageState();
}

class _FormatosPageState extends State<FormatosPage> {
  // Controladores para entrada directa
  late final TextEditingController _margenErrorController;
  late final TextEditingController _costoMateriaPrimaController;

  // Claves para validación de formularios
  final _margenErrorKey = GlobalKey<FormFieldState>();
  final _costoMateriaPrimaKey = GlobalKey<FormFieldState>();

  @override
  void initState() {
    super.initState();
    _margenErrorController = TextEditingController(text: FormatosService.margenError.toStringAsFixed(0));
    _costoMateriaPrimaController = TextEditingController(text: FormatosService.costoMateriaPrima.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _margenErrorController.dispose();
    _costoMateriaPrimaController.dispose();
    super.dispose();
  }

  String? _validarMargenError(String? value) {
    if (value == null || value.isEmpty) {
      return 'El margen de error no puede estar vacío';
    }
    final numero = double.tryParse(value.replaceAll(',', '.'));
    if (numero == null) {
      return 'Ingresa un número válido';
    }
    if (numero < 0) {
      return 'El margen no puede ser negativo';
    }
    if (numero > 100) {
      return 'El margen no puede ser mayor a 100%';
    }
    return null;
  }

  String? _validarCostoMateriaPrima(String? value) {
    if (value == null || value.isEmpty) {
      return 'El % CMP no puede estar vacío';
    }
    final numero = double.tryParse(value.replaceAll(',', '.'));
    if (numero == null) {
      return 'Ingresa un número válido';
    }
    if (numero <= 0) {
      return 'El % CMP debe ser mayor a 0';
    }
    if (numero > 100) {
      return 'El % CMP no puede ser mayor a 100%';
    }
    return null;
  }

  void _guardarValores() {
    // Validar ambos campos
    final margenErrorValido = _margenErrorKey.currentState?.validate() ?? false;
    final costoMateriaPrimaValido = _costoMateriaPrimaKey.currentState?.validate() ?? false;

    if (!margenErrorValido || !costoMateriaPrimaValido) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor corrige los errores antes de guardar'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Guardar valores
    final margenError = double.parse(_margenErrorController.text.replaceAll(',', '.'));
    final costoMateriaPrima = double.parse(_costoMateriaPrimaController.text.replaceAll(',', '.'));

    FormatosService.actualizarMargenError(margenError);
    FormatosService.actualizarCostoMateriaPrima(costoMateriaPrima);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Valores guardados exitosamente'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Formatos"),
      ),
      body: Form(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Margen de error
              const Text(
                "Margen de error o variación (%)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              // pequeño espacio antes de la caja y campo % afuera
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: _margenErrorKey,
                      controller: _margenErrorController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Ingresa margen de error',
                        border: OutlineInputBorder(),
                      ),
                      validator: _validarMargenError,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('%', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text("Valor actual: ${FormatosService.margenError.toStringAsFixed(0)}%"),

              const SizedBox(height: 30),

              // Costo materia prima
              const Text(
                "% Costo de materia prima establecida por gerencia (%CMP)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              // pequeño espacio antes de la caja y campo % afuera
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: _costoMateriaPrimaKey,
                      controller: _costoMateriaPrimaController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Ingresa % CMP',
                        border: OutlineInputBorder(),
                      ),
                      validator: _validarCostoMateriaPrima,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('%', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text("Valor actual: ${FormatosService.costoMateriaPrima.toStringAsFixed(0)}%"),

              const SizedBox(height: 30),

              // IVA fijo
              const Text(
                "3. IVA",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                "${FormatosService.iva.toStringAsFixed(0)}%",
                style: const TextStyle(fontSize: 18),
              ),

              // Spacer para empujar el botón hacia abajo
              const Spacer(),

              // Botón de guardar
              Center(
                child: ElevatedButton(
                  onPressed: _guardarValores,
                  child: const Text('Guardar valores'),
                ),
              ),
              const SizedBox(height: 16), // Espacio adicional en la parte inferior
            ],
          ),
        ),
      ),
    );
  }
}
