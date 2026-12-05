import 'package:final_proyect/models/gasto.dart';
import 'package:final_proyect/utils/validadores.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validadores.correo', () {
    test('rechaza un correo vacío', () {
      expect(Validadores.correo(''), isNotNull);
    });

    test('rechaza un correo sin arroba', () {
      expect(Validadores.correo('correo.com'), isNotNull);
    });

    test('rechaza un correo demasiado largo', () {
      final largo = '${'a' * 250}@b.com';
      expect(Validadores.correo(largo), 'El correo es demasiado largo');
    });

    test('acepta un correo válido', () {
      expect(Validadores.correo('alumno@correo.com'), isNull);
    });
  });

  group('Validadores.passwordRegistro', () {
    test('rechaza una contraseña vacía', () {
      expect(Validadores.passwordRegistro(''), 'Crea una contraseña');
    });

    test('rechaza menos de 12 caracteres', () {
      expect(Validadores.passwordRegistro('Corta1'), 'Mínimo 12 caracteres');
    });

    test('rechaza una contraseña sin números', () {
      expect(
        Validadores.passwordRegistro('SoloLetrasLargas'),
        'Debe incluir al menos un número',
      );
    });

    test('rechaza una contraseña sin letras', () {
      expect(
        Validadores.passwordRegistro('123456789012'),
        'Debe incluir al menos una letra',
      );
    });

    test('rechaza más de 64 caracteres', () {
      expect(
        Validadores.passwordRegistro('a1' * 33),
        'Máximo 64 caracteres',
      );
    });

    test('acepta una contraseña válida', () {
      expect(Validadores.passwordRegistro('Prueba1234567'), isNull);
    });
  });

  group('Validadores.passwordLogin', () {
    test('rechaza vacía o nula', () {
      expect(Validadores.passwordLogin(''), isNotNull);
      expect(Validadores.passwordLogin(null), isNotNull);
    });

    test('acepta cualquier contraseña no vacía', () {
      expect(Validadores.passwordLogin('x'), isNull);
    });
  });

  group('Validadores.nombre', () {
    test('rechaza vacío y muy corto', () {
      expect(Validadores.nombre(''), 'Ingresa tu nombre');
      expect(Validadores.nombre('A'), 'El nombre es muy corto');
    });

    test('rechaza más de 60 caracteres', () {
      expect(Validadores.nombre('a' * 61), 'Máximo 60 caracteres');
    });

    test('acepta un nombre válido', () {
      expect(Validadores.nombre('Oscar'), isNull);
    });
  });

  group('Formato de datos', () {
    test('formatearMonto muestra dos decimales', () {
      expect(formatearMonto(80), '\$80.00');
      expect(formatearMonto(18.5), '\$18.50');
    });

    test('formatearFecha usa dd/MM/yyyy', () {
      expect(formatearFecha(DateTime(2026, 12, 4)), '04/12/2026');
    });

    test('iconoDeCategoria no falla con una categoría desconocida', () {
      expect(iconoDeCategoria('Inventada'), iconoDeCategoria('Otros'));
    });
  });
}