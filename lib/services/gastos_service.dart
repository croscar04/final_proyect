import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/gasto.dart';

/// Lee y escribe los gastos del usuario actual en Firestore.
/// Ruta: users/{uid}/gastos/{gastoId}
class GastosService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _coleccion() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('No hay una sesión iniciada');
    }
    return _db.collection('users').doc(uid).collection('gastos');
  }

  /// Emite la lista de gastos cada vez que algo cambia en Firestore
  /// (tiempo real), del más reciente al más antiguo.
  Stream<List<Gasto>> gastosEnTiempoReal() {
    return _coleccion()
        .orderBy('fecha', descending: true)
        .snapshots()
        .map(
          (consulta) => consulta.docs.map(Gasto.desdeDocumento).toList(),
    );
  }

  /// Crea el gasto o lo actualiza si ya existe (mismo id).
  Future<void> guardar(Gasto gasto) {
    return _coleccion()
        .doc(gasto.id)
        .set(gasto.aMapa(), SetOptions(merge: true));
  }

  Future<void> eliminar(String id) {
    return _coleccion().doc(id).delete();
  }
}