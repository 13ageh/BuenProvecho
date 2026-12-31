import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/perfil.dart';
import 'package:flutter_application_1/screens/auth/login_screen.dart';
import 'package:flutter_application_1/screens/profile/edit_profile_screen.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'package:flutter_application_1/services/perfil_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Perfil? _perfil;
  String? _avatar;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _error = null);
    try {
      final perfil = await PerfilService.obtener();
      if (!mounted) return;
      setState(() {
        _perfil = perfil;
        _avatar = perfil.avatar;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.sesionVencida) {
        await _cerrarSesion();
      } else {
        setState(() => _error = e.mensaje);
      }
    }
  }

  Future<void> _cerrarSesion() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _cambiarAvatar(String nuevo) async {
    final anterior = _avatar;
    setState(() => _avatar = nuevo);
    try {
      await PerfilService.actualizar({'avatar': nuevo});
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _avatar = anterior);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.mensaje)));
    }
  }

  Future<void> _editar(Perfil perfil) async {
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditProfileScreen(perfil: perfil)),
    );
    // También al cancelar: pudo guardarse una parte antes de un error.
    if (!mounted) return;
    await _cargar();
    if (!mounted || guardado != true) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Perfil guardado')));
  }

  String _resumenPresupuesto(Perfil p) => p.presupuesto == null
      ? 'Sin definir'
      : '\$${p.presupuesto!.toStringAsFixed(2)} ${p.periodo ?? ''}'.trim();

  String _nombres(List<Opcion> opciones) =>
      opciones.isEmpty ? 'Ninguna' : opciones.map((o) => o.nombre).join(', ');

  @override
  Widget build(BuildContext context) {
    final perfil = _perfil;
    if (perfil == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7F3ED),
        body: Center(
          child: _error == null
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    TextButton(
                      onPressed: _cargar,
                      child: const Text('Reintentar'),
                    ),
                    TextButton(
                      onPressed: _cerrarSesion,
                      child: const Text('Cerrar sesión'),
                    ),
                  ],
                ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3ED),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Banner superior
              Container(
                height: 300,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFF7BAE7F),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Avatar seleccionado
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 50,
                        backgroundImage: AssetImage(rutaAvatar(_avatar)),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      perfil.nombre,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 15),

                    // Lista de avatares
                    SizedBox(
                      height: 70,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        itemCount: avatares.length,
                        itemBuilder: (context, index) {
                          final isSelected =
                              rutaAvatar(_avatar) ==
                              rutaAvatar(avatares[index]);

                          return GestureDetector(
                            onTap: () => _cambiarAvatar(avatares[index]),
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.transparent,
                                  width: 3,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: CircleAvatar(
                                radius: 25,
                                backgroundImage: AssetImage(
                                  rutaAvatar(avatares[index]),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Datos del perfil
              _dato(Icons.email, 'Correo', perfil.email),
              _dato(Icons.payments, 'Presupuesto', _resumenPresupuesto(perfil)),
              _dato(Icons.warning_amber, 'Alergias', _nombres(perfil.alergias)),
              _dato(
                Icons.restaurant_menu,
                'Preferencias',
                _nombres(perfil.preferencias),
              ),

              const SizedBox(height: 15),

              // Opciones
              profileOption(
                Icons.person,
                "Editar perfil",
                () => _editar(perfil),
              ),

              profileOption(Icons.logout, "Cerrar sesión", _cerrarSesion),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dato(IconData icon, String titulo, String valor) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 30),
      leading: Icon(icon, color: const Color.fromARGB(255, 30, 107, 33)),
      title: Text(titulo),
      subtitle: Text(valor),
    );
  }

  Widget profileOption(IconData icon, String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Material(
        color: Colors.white,
        elevation: 1,
        borderRadius: BorderRadius.circular(18),
        child: ListTile(
          onTap: onTap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          leading: Icon(icon, color: const Color.fromARGB(255, 30, 107, 33)),
          title: Text(title),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        ),
      ),
    );
  }
}
