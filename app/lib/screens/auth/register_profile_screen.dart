import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/perfil.dart';
import 'package:flutter_application_1/screens/navigation/main_navigation.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'package:flutter_application_1/services/perfil_service.dart';

class RegisterProfileScreen extends StatefulWidget {
  final String name;
  final String email;
  final String password;

  const RegisterProfileScreen({
    super.key,
    required this.name,
    required this.email,
    required this.password,
  });

  @override
  State<RegisterProfileScreen> createState() => _RegisterProfileScreenState();
}

class _RegisterProfileScreenState extends State<RegisterProfileScreen> {
  String? selectedAvatar;
  bool _cargando = false;
  bool _cuentaCreada = false;

  Future<void> _finalizar() async {
    setState(() => _cargando = true);
    try {
      // Si falla algo después de crear la cuenta, el reintento no la duplica.
      if (!_cuentaCreada) {
        await AuthService.register(
          nombre: widget.name,
          email: widget.email,
          password: widget.password,
        );
        _cuentaCreada = true;
      }
      await AuthService.login(email: widget.email, password: widget.password);
      if (selectedAvatar != null) {
        await PerfilService.actualizar({'avatar': selectedAvatar});
      }
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigation()),
        (_) => false,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.mensaje)));
      setState(() => _cargando = false);
    }
  }

  // =========================
  // AVATAR GRANDE
  // =========================
  Widget avatarPreview() {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (context) => avatarSelector(),
        );
      },
      child: Column(
        children: [
          CircleAvatar(
            radius: 80,
            backgroundColor: const Color.fromARGB(255, 245, 205, 195),
            backgroundImage: selectedAvatar == null
                ? null
                : AssetImage(rutaAvatar(selectedAvatar)),
            child: selectedAvatar == null
                ? const Icon(Icons.person, size: 70, color: Color(0xFFBA2D0B))
                : null,
          ),
          const SizedBox(height: 12),
          const Text(
            "Escoge tu avatar",
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF0B5351),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // SELECTOR DE AVATARES
  // =========================
  Widget avatarSelector() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: GridView.builder(
        itemCount: avatares.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemBuilder: (context, index) {
          final id = avatares[index];

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedAvatar = id;
              });
              Navigator.pop(context);
            },
            child: CircleAvatar(
              radius: 35,
              backgroundColor: const Color.fromARGB(255, 167, 212, 197),
              backgroundImage: AssetImage(rutaAvatar(id)),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3ED),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0B5351),
        title: const Text(
          "Completa tu perfil",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // =========================
            // AVATAR
            // =========================
            avatarPreview(),

            const SizedBox(height: 40),

            // =========================
            // BOTÓN
            // =========================
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFBB13C),
                foregroundColor: const Color.fromARGB(255, 0, 0, 0),
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _cargando ? null : _finalizar,
              child: Text(
                _cargando ? "Creando cuenta..." : "Finalizar registro",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
