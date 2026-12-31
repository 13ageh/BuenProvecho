import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/perfil.dart';
import 'package:flutter_application_1/screens/auth/validadores.dart';
import 'package:flutter_application_1/screens/theme/app_colors.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/services/perfil_service.dart';

/// Devuelve `true` al cerrarse si se guardaron cambios.
class EditProfileScreen extends StatefulWidget {
  final Perfil perfil;

  const EditProfileScreen({super.key, required this.perfil});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _presupuesto;
  late String _periodo;
  late final Set<int> _alergias;
  late final Set<int> _preferencias;
  late Future<List<List<Opcion>>> _catalogos;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final p = widget.perfil;
    _nombre = TextEditingController(text: p.nombre);
    _presupuesto = TextEditingController(
      text: p.presupuesto?.toStringAsFixed(2) ?? '',
    );
    _periodo = p.periodo ?? 'semanal';
    _alergias = p.alergias.map((o) => o.id).toSet();
    _preferencias = p.preferencias.map((o) => o.id).toSet();
    _catalogos = _cargarCatalogos();
  }

  Future<List<List<Opcion>>> _cargarCatalogos() => Future.wait([
    PerfilService.catalogoAlergias(),
    PerfilService.catalogoPreferencias(),
  ]);

  @override
  void dispose() {
    _nombre.dispose();
    _presupuesto.dispose();
    super.dispose();
  }

  String? _validarPresupuesto(String? v) {
    final texto = v?.trim() ?? '';
    if (texto.isEmpty) return null;
    return RegExp(r'^\d{1,8}([.,]\d{1,2})?$').hasMatch(texto)
        ? null
        : 'Escribe una cantidad, por ejemplo 350.50';
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);
    final texto = _presupuesto.text.trim().replaceAll(',', '.');
    try {
      // Las alergias van primero: son el dato más importante de conservar.
      await PerfilService.guardarAlergias(_alergias);
      await PerfilService.guardarPreferencias(_preferencias);
      await PerfilService.actualizar({
        'nombre': _nombre.text.trim(),
        'presupuesto': texto.isEmpty ? null : double.parse(texto),
        'periodo_presupuesto': texto.isEmpty ? null : _periodo,
      });
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.sesionVencida
                ? 'Tu sesión venció. Vuelve a iniciar sesión.'
                : 'No se guardó todo. ${e.mensaje}',
          ),
        ),
      );
      setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Editar perfil'),
        backgroundColor: AppColors.background,
      ),
      body: FutureBuilder<List<List<Opcion>>>(
        future: _catalogos,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No se pudieron cargar las opciones.'),
                  TextButton(
                    onPressed: () =>
                        setState(() => _catalogos = _cargarCatalogos()),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          return _formulario(snapshot.data![0], snapshot.data![1]);
        },
      ),
    );
  }

  Widget _formulario(List<Opcion> alergias, List<Opcion> preferencias) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _nombre,
              validator: validarNombre,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _presupuesto,
              validator: _validarPresupuesto,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Presupuesto para comida (opcional)',
                prefixText: '\$ ',
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _periodo,
              decoration: const InputDecoration(labelText: 'Periodo'),
              items: const [
                DropdownMenuItem(value: 'diario', child: Text('Diario')),
                DropdownMenuItem(value: 'semanal', child: Text('Semanal')),
                DropdownMenuItem(value: 'mensual', child: Text('Mensual')),
              ],
              onChanged: (v) => _periodo = v ?? _periodo,
            ),
            const SizedBox(height: 24),
            _opciones('Alergias', alergias, _alergias),
            const SizedBox(height: 24),
            _opciones('Preferencias', preferencias, _preferencias),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _guardando ? null : _guardar,
                child: Text(_guardando ? 'Guardando...' : 'Guardar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _opciones(String titulo, List<Opcion> opciones, Set<int> elegidas) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final o in opciones)
              FilterChip(
                label: Text(o.nombre),
                selected: elegidas.contains(o.id),
                onSelected: (marcada) => setState(
                  () => marcada ? elegidas.add(o.id) : elegidas.remove(o.id),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
