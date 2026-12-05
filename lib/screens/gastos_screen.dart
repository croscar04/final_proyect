import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/gasto.dart';
import '../services/auth_service.dart';
import '../services/gastos_service.dart';
import 'gasto_form_screen.dart';

class GastosScreen extends StatefulWidget {
  const GastosScreen({super.key});

  @override
  State<GastosScreen> createState() => _GastosScreenState();
}

class _GastosScreenState extends State<GastosScreen> {
  final _servicio = GastosService();
  late final Stream<List<Gasto>> _flujo;

  /// Ids de gastos que el usuario acaba de deslizar para eliminar.
  /// Se ocultan al instante para que el Dismissible salga del árbol
  /// sin esperar a que Firestore confirme el borrado.
  final Set<String> _ocultos = {};

  @override
  void initState() {
    super.initState();
    _flujo = _servicio.gastosEnTiempoReal();
  }

  void _mostrarMensaje(String texto, {SnackBarAction? accion}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto), action: accion));
  }

  Future<void> _abrirFormulario([Gasto? gasto]) async {
    final resultado = await Navigator.push<Gasto>(
      context,
      MaterialPageRoute(builder: (_) => GastoFormScreen(gasto: gasto)),
    );

    if (resultado == null || !mounted) return;

    try {
      await _servicio.guardar(resultado);
    } catch (_) {
      _mostrarMensaje('No se pudo guardar el gasto. Intenta de nuevo.');
    }
  }

  Future<void> _eliminar(Gasto gasto) async {
    setState(() => _ocultos.add(gasto.id));

    _mostrarMensaje(
      'Gasto eliminado',
      accion: SnackBarAction(
        label: 'Deshacer',
        onPressed: () => _deshacerEliminacion(gasto),
      ),
    );

    try {
      await _servicio.eliminar(gasto.id);
    } catch (_) {
      if (mounted) setState(() => _ocultos.remove(gasto.id));
      _mostrarMensaje('No se pudo eliminar el gasto. Intenta de nuevo.');
    }
  }

  Future<void> _deshacerEliminacion(Gasto gasto) async {
    if (mounted) setState(() => _ocultos.remove(gasto.id));
    try {
      await _servicio.guardar(gasto);
    } catch (_) {
      _mostrarMensaje('No se pudo restaurar el gasto.');
    }
  }

  Future<void> _cerrarSesion() async {
    await AuthService().cerrarSesion();
    // No hay que navegar: AuthGate detecta que no hay sesión
    // y muestra el login.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis gastos'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Agregar gasto'),
      ),
      body: StreamBuilder<List<Gasto>>(
        stream: _flujo,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            if (kDebugMode) {
              debugPrint('Error al leer gastos: ${snapshot.error}');
            }
            return const _EstadoError();
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final gastos = snapshot.data!
              .where((gasto) => !_ocultos.contains(gasto.id))
              .toList();
          final total = gastos.fold<double>(0, (suma, g) => suma + g.monto);

          return Column(
            children: [
              _ResumenTotal(total: total, cantidad: gastos.length),
              Expanded(
                child: gastos.isEmpty
                    ? const _EstadoVacio()
                    : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: gastos.length,
                  itemBuilder: (context, indice) {
                    final gasto = gastos[indice];
                    return Dismissible(
                      key: ValueKey(gasto.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Theme.of(context).colorScheme.error,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        child: Icon(
                          Icons.delete_outline,
                          color: Theme.of(context).colorScheme.onError,
                        ),
                      ),
                      onDismissed: (_) => _eliminar(gasto),
                      child: ListTile(
                        onTap: () => _abrirFormulario(gasto),
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .secondaryContainer,
                          child: Icon(
                            iconoDeCategoria(gasto.categoria),
                            color: Theme.of(context)
                                .colorScheme
                                .onSecondaryContainer,
                          ),
                        ),
                        title: Text(gasto.descripcion),
                        subtitle: Text(
                          '${gasto.categoria} • ${formatearFecha(gasto.fecha)}',
                        ),
                        trailing: Text(
                          formatearMonto(gasto.monto),
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Tarjeta superior con el total gastado.
class _ResumenTotal extends StatelessWidget {
  final double total;
  final int cantidad;

  const _ResumenTotal({required this.total, required this.cantidad});

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.all(16),
      color: esquema.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.savings_outlined,
                size: 40, color: esquema.onPrimaryContainer),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total gastado',
                    style: textos.labelLarge
                        ?.copyWith(color: esquema.onPrimaryContainer),
                  ),
                  Text(
                    formatearMonto(total),
                    style: textos.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: esquema.onPrimaryContainer,
                    ),
                  ),
                  Text(
                    cantidad == 1 ? '1 gasto' : '$cantidad gastos',
                    style: textos.bodySmall
                        ?.copyWith(color: esquema.onPrimaryContainer),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mensaje cuando no hay gastos.
class _EstadoVacio extends StatelessWidget {
  const _EstadoVacio();

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long_outlined,
                size: 64, color: esquema.outline),
            const SizedBox(height: 16),
            Text(
              'Aún no tienes gastos',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Toca "Agregar gasto" para registrar el primero.',
              textAlign: TextAlign.center,
              style: TextStyle(color: esquema.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mensaje cuando falla la lectura de Firestore.
class _EstadoError extends StatelessWidget {
  const _EstadoError();

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 64, color: esquema.error),
            const SizedBox(height: 16),
            Text(
              'No se pudieron cargar tus gastos',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Revisa tu conexión e inténtalo de nuevo más tarde.',
              textAlign: TextAlign.center,
              style: TextStyle(color: esquema.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}