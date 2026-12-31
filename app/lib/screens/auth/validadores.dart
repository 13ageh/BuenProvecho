import 'dart:convert';

String? validarNombre(String? v) {
  final n = v?.trim().length ?? 0;
  if (n < 2) return 'Escribe tu nombre';
  return n > 100 ? 'Máximo 100 caracteres' : null;
}

String? validarCorreo(String? v) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v?.trim() ?? '')
    ? null
    : 'Escribe un correo válido';

String? validarPasswordNueva(String? v) {
  if ((v ?? '').length < 8) return 'Usa al menos 8 caracteres';
  return utf8.encode(v!).length > 72 ? 'Es demasiado larga' : null;
}
