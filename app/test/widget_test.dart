import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/models/perfil.dart';
import 'package:flutter_application_1/models/receta.dart';
import 'package:flutter_application_1/screens/auth/validadores.dart';
import 'package:flutter_application_1/services/api_service.dart';

void main() {
  testWidgets('el login no deja entrar con los campos vacíos', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.ensureVisible(find.text('LOGIN'));
    await tester.tap(find.text('LOGIN'));
    await tester.pump();

    expect(find.text('Escribe un correo válido'), findsOneWidget);
    expect(find.text('Escribe tu contraseña'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
  });

  test('valida los datos de registro', () {
    expect(validarCorreo('ana@example.com'), isNull);
    expect(validarCorreo('ana'), isNotNull);
    expect(validarNombre('  '), isNotNull);
    expect(validarPasswordNueva('1234567'), isNotNull);
    expect(validarPasswordNueva('12345678'), isNull);
  });

  test('muestra el mensaje de error de la API con acentos', () {
    final respuesta = http.Response.bytes(
      utf8.encode('{"detail":"Correo o contraseña incorrectos."}'),
      401,
    );
    expect(
      () => ApiService.handleResponse(respuesta),
      throwsA(
        isA<ApiException>()
            .having((e) => e.mensaje, 'mensaje', contains('contraseña'))
            .having((e) => e.sesionVencida, 'sesionVencida', isTrue),
      ),
    );
  });

  test('un avatar desconocido usa el primero', () {
    expect(rutaAvatar('avatar3'), 'assets/images/avatar3.png');
    expect(rutaAvatar('A7'), 'assets/images/avatar1.png');
  });

  test('una receta sin todos los precios no muestra un costo engañoso', () {
    Receta receta(bool completo) => Receta.fromJson({
      'id': 1,
      'nombre': 'Arroz',
      'costo_total_estimado': 10,
      'costo_por_porcion': 5,
      'costo_completo': completo,
      'ingredientes': [],
    });
    expect(receta(true).costoTexto, '\$5.00 por porción');
    expect(receta(false).costoTexto, 'Costo incompleto');
  });
}
