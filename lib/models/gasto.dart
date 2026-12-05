import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Categorías disponibles para clasificar un gasto.
const List<String> categoriasGasto = [
  'Comida',
  'Transporte',
  'Escuela',
  'Entretenimiento',
  'Otros',
];

/// Ícono que representa a cada categoría.
IconData iconoDeCategoria(String categoria) {
  switch (categoria) {
    case 'Comida':
      return Icons.restaurant;
    case 'Transporte':
      return Icons.directions_bus;
    case 'Escuela':
      return Icons.school;
    case 'Entretenimiento':
      return Icons.movie;
    default:
      return Icons.category;
  }
}

/// Devuelve la fecha como dd/MM/yyyy.
String formatearFecha(DateTime fecha) {
  final dia = fecha.day.toString().padLeft(2, '0');
  final mes = fecha.month.toString().padLeft(2, '0');
  return '$dia/$mes/${fecha.year}';
}

/// Devuelve el monto como $0.00.
String formatearMonto(double monto) => '\$${monto.toStringAsFixed(2)}';

/// Un gasto registrado por el usuario.
class Gasto {
  final String id;
  final String descripcion;
  final double monto;
  final String categoria;
  final DateTime fecha;

  const Gasto({
    required this.id,
    required this.descripcion,
    required this.monto,
    required this.categoria,
    required this.fecha,
  });

  /// Convierte el gasto a los datos que se guardan en Firestore.
  Map<String, dynamic> aMapa() {
    return {
      'descripcion': descripcion,
      'monto': monto,
      'categoria': categoria,
      'fecha': Timestamp.fromDate(fecha),
      'actualizadoEn': FieldValue.serverTimestamp(),
    };
  }

  /// Reconstruye un gasto a partir de un documento de Firestore.
  /// Valida los tipos para que un dato dañado no rompa la app.
  factory Gasto.desdeDocumento(
      QueryDocumentSnapshot<Map<String, dynamic>> documento,
      ) {
    final datos = documento.data();
    final categoria = datos['categoria'];

    return Gasto(
      id: documento.id,
      descripcion: (datos['descripcion'] as String?) ?? '',
      monto: (datos['monto'] as num?)?.toDouble() ?? 0,
      categoria: categoria is String && categoriasGasto.contains(categoria)
          ? categoria
          : 'Otros',
      fecha: (datos['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}