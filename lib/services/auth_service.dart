import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Encapsula la autenticación con Firebase y el perfil del usuario.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Emite el usuario actual cada vez que inicia o cierra sesión.
  Stream<User?> get estadoSesion => _auth.authStateChanges();

  User? get usuarioActual => _auth.currentUser;

  /// Crea la cuenta, guarda el perfil en Firestore (users/{uid})
  /// y envía el correo de verificación.
  Future<void> registrar({
    required String nombre,
    required String correo,
    required String password,
  }) async {
    final credencial = await _auth.createUserWithEmailAndPassword(
      email: correo.trim(),
      password: password,
    );

    final usuario = credencial.user!;
    await usuario.updateDisplayName(nombre.trim());

    await _db.collection('users').doc(usuario.uid).set({
      'nombre': nombre.trim(),
      'correo': correo.trim(),
      'creadoEn': FieldValue.serverTimestamp(),
    });

    try {
      await usuario.sendEmailVerification();
    } catch (_) {
      // Si el correo no se pudo enviar, no se bloquea el registro.
    }
  }

  Future<void> iniciarSesion({
    required String correo,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: correo.trim(),
      password: password,
    );
  }

  Future<void> cerrarSesion() => _auth.signOut();

  /// Traduce los códigos de Firebase a mensajes seguros para el usuario.
  /// Para el login se usa un mensaje genérico: así no se revela si el
  /// correo existe o si lo que falló fue la contraseña.
  String mensajeDeError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'Correo o contraseña incorrectos';
      case 'invalid-email':
        return 'El correo no es válido';
      case 'user-disabled':
        return 'Esta cuenta está deshabilitada';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera unos minutos e intenta de nuevo';
      case 'email-already-in-use':
        return 'Ese correo ya está registrado';
      case 'weak-password':
        return 'La contraseña es demasiado débil';
      case 'network-request-failed':
        return 'Sin conexión. Revisa tu internet';
      case 'operation-not-allowed':
        return 'El acceso con correo no está habilitado en Firebase';
      default:
        return 'No se pudo completar la operación. Intenta de nuevo';
    }
  }
}