import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/receta.dart';
import 'package:flutter_application_1/screens/recipes/recipe_detail_screen.dart';
import 'package:flutter_application_1/screens/theme/app_colors.dart';
import 'package:flutter_application_1/services/recetas_service.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  late Future<List<Receta>> _recetas = _cargar();

  /// De menor a mayor costo; las de costo incompleto van al final.
  Future<List<Receta>> _cargar() async {
    final recetas = await RecetasService.listar();
    recetas.sort((a, b) {
      if (a.costoCompleto != b.costoCompleto) return a.costoCompleto ? -1 : 1;
      return a.costoPorPorcion.compareTo(b.costoPorPorcion);
    });
    return recetas;
  }

  Future<void> _recargar() async {
    final nueva = _cargar();
    setState(() => _recetas = nueva);
    try {
      await nueva;
    } catch (_) {
      // FutureBuilder muestra el error.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Recetas 🥗"),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _recargar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Receta>>(
        future: _recetas,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No se pudieron cargar las recetas.'),
                  TextButton(
                    onPressed: _recargar,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          final recetas = snapshot.data!;
          if (recetas.isEmpty) {
            return const Center(child: Text('Todavía no hay recetas.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: recetas.length + 1,
            itemBuilder: (context, i) => i == 0
                ? const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Text(
                      "De menor a mayor costo por porción",
                      style: TextStyle(color: Color(0xFF0B5351)),
                    ),
                  )
                : RecipeCard(receta: recetas[i - 1]),
          );
        },
      ),
    );
  }
}

class RecipeCard extends StatelessWidget {
  final Receta receta;

  const RecipeCard({super.key, required this.receta});

  @override
  Widget build(BuildContext context) {
    final tiempo = receta.tiempoPreparacionMin;
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Material(
        color: Colors.white,
        elevation: 1,
        borderRadius: BorderRadius.circular(20),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          leading: const CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.background,
            child: Icon(Icons.restaurant, color: AppColors.primary),
          ),
          title: Text(
            receta.nombre,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: Text(
            [receta.costoTexto, if (tiempo != null) '$tiempo min'].join(' • '),
          ),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  RecipeDetailScreen(id: receta.id, nombre: receta.nombre),
            ),
          ),
        ),
      ),
    );
  }
}
