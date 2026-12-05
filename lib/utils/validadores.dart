/// Validaciones reutilizables para los formularios.
class Validadores {
  static final RegExp _regexCorreo = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? correo(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Ingresa tu correo';
    if (texto.length > 254) return 'El correo es demasiado largo';
    if (!_regexCorreo.hasMatch(texto)) return 'Ingresa un correo válido';
    return null;
  }

  /// Para el login solo se exige que no esté vacía.
  /// Así las cuentas creadas con la regla anterior siguen entrando.
  static String? passwordLogin(String? valor) {
    if (valor == null || valor.isEmpty) return 'Ingresa tu contraseña';
    return null;
  }

  /// Para el registro se exige una contraseña más robusta (ASVS: 12+).
  static String? passwordRegistro(String? valor) {
    if (valor == null || valor.isEmpty) return 'Crea una contraseña';
    if (valor.length < 12) return 'Mínimo 12 caracteres';
    if (valor.length > 64) return 'Máximo 64 caracteres';
    if (!RegExp(r'[A-Za-z]').hasMatch(valor)) {
      return 'Debe incluir al menos una letra';
    }
    if (!RegExp(r'[0-9]').hasMatch(valor)) {
      return 'Debe incluir al menos un número';
    }
    return null;
  }

  static String? nombre(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Ingresa tu nombre';
    if (texto.length < 2) return 'El nombre es muy corto';
    if (texto.length > 60) return 'Máximo 60 caracteres';
    return null;
  }
}