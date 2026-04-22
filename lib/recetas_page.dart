import 'package:flutter/material.dart';
import 'package:recetas/recetas_page/receta_detail_page.dart';
import 'package:recetas/services/recetas_service.dart'; // nuevo import
import 'package:recetas/Formatos/formatos_service.dart'; // import para cálculos

class RecetasPage extends StatefulWidget {
  const RecetasPage({super.key});

  @override
  State<RecetasPage> createState() => _RecetasPageState();
}

class _RecetasPageState extends State<RecetasPage> {
  List<Receta> _recetas = [];

  @override
  void initState() {
    super.initState();
    _cargarFormatos();
    _cargarRecetas();
  }

  Future<void> _cargarFormatos() async {
    await FormatosService.cargarValores();
  }

  Future<void> _cargarRecetas() async {
    final recetas = await RecetasService.cargarRecetas();
    setState(() {
      _recetas = recetas;
    });
  }

  void _agregarReceta() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RecetaDetailPage()),
    );
    // Recargar las recetas después de agregar una nueva
    _cargarRecetas();
  }

  String _calcularRangoPPV(Receta receta) {
    if (receta.cantidadPersonas <= 0 || receta.ingredientes.isEmpty) {
      return 'PPV: N/A';
    }

    // Calcular costo total
    final costoTotal = receta.ingredientes.fold(0.0, (sum, i) => sum + i.costoArticulo);

    // Costo con margen de error
    final costoConMargen = costoTotal + (costoTotal * FormatosService.margenError / 100);

    // Costo por porción
    final costoPorPorcion = costoConMargen / receta.cantidadPersonas;

    // Precio potencial de venta
    final precioPotencial = costoPorPorcion / (FormatosService.costoMateriaPrima / 100);

    // Rango del 5%
    final lower = (precioPotencial * 0.95).round();
    final upper = (precioPotencial * 1.05).round();

    return 'PPV: $lower - $upper';
  }

  @override
  Widget build(BuildContext context) {
    if (_recetas.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant_menu,
              size: 80,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              '"Huevos a la mexicana"',
              style: TextStyle(
                fontSize: 24,
                fontStyle: FontStyle.italic,
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w300,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              '(Ejemplo de receta)',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 48),
            FilledButton.icon(
              onPressed: _agregarReceta,
              icon: const Icon(Icons.add),
              label: const Text('Agregar Primera Receta'),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        ListView.builder(
          itemCount: _recetas.length,
          itemBuilder: (context, index) {
            final receta = _recetas[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: const Icon(Icons.restaurant, size: 40),
                title: Text(
                  receta.nombre,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _calcularRangoPPV(receta) + ' \$',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${receta.cantidadPersonas} personas • ${receta.ingredientes.length} ingredientes',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  // Navegar a la página de detalle para editar la receta
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RecetaDetailPage(receta: receta),
                    ),
                  ).then((_) {
                    // Recargar las recetas después de editar
                    _cargarRecetas();
                  });
                },
              ),
            );
          },
        ),
        Positioned(
          bottom: 16,
          right: 16,
          child: FloatingActionButton(
            onPressed: _agregarReceta,
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
