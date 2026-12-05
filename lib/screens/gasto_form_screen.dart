import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/gasto.dart';

class GastoFormScreen extends StatefulWidget {
  /// Si es null, el formulario crea un gasto nuevo.
  /// Si trae un gasto, el formulario lo edita.
  final Gasto? gasto;

  const GastoFormScreen({super.key, this.gasto});

  @override
  State<GastoFormScreen> createState() => _GastoFormScreenState();
}

class _GastoFormScreenState extends State<GastoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _descripcionCtrl;
  late final TextEditingController _montoCtrl;
  late String _categoria;
  late DateTime _fecha;

  bool get _esEdicion => widget.gasto != null;

  @override
  void initState() {
    super.initState();
    final gasto = widget.gasto;
    _descripcionCtrl = TextEditingController(text: gasto?.descripcion ?? '');
    _montoCtrl = TextEditingController(
      text: gasto != null ? gasto.monto.toStringAsFixed(2) : '',
    );
    _categoria = gasto?.categoria ?? categoriasGasto.first;
    _fecha = gasto?.fecha ?? DateTime.now();
  }

  @override
  void dispose() {
    _descripcionCtrl.dispose();
    _montoCtrl.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Fecha del gasto',
    );
    if (elegida != null && mounted) {
      setState(() => _fecha = elegida);
    }
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;

    final monto = double.parse(_montoCtrl.text.trim().replaceAll(',', '.'));

    final gasto = Gasto(
      id: widget.gasto?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      descripcion: _descripcionCtrl.text.trim(),
      monto: monto,
      categoria: _categoria,
      fecha: _fecha,
    );

    // Devuelve el gasto a la pantalla anterior.
    Navigator.pop(context, gasto);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar gasto' : 'Agregar gasto'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _descripcionCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      maxLength: 100,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                        prefixIcon: Icon(Icons.edit_outlined),
                      ),
                      validator: (valor) {
                        final texto = valor?.trim() ?? '';
                        if (texto.isEmpty) return 'Escribe una descripción';
                        if (texto.length > 100) return 'Máximo 100 caracteres';
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _montoCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Monto',
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      validator: (valor) {
                        final texto =
                        (valor ?? '').trim().replaceAll(',', '.');
                        final monto = double.tryParse(texto);
                        if (monto == null) return 'Ingresa un monto válido';
                        if (monto <= 0) return 'Debe ser mayor a 0';
                        if (monto > 1000000) return 'Monto demasiado alto';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _categoria,
                      decoration: const InputDecoration(
                        labelText: 'Categoría',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: categoriasGasto
                          .map(
                            (categoria) => DropdownMenuItem(
                          value: categoria,
                          child: Row(
                            children: [
                              Icon(iconoDeCategoria(categoria), size: 20),
                              const SizedBox(width: 12),
                              Text(categoria),
                            ],
                          ),
                        ),
                      )
                          .toList(),
                      onChanged: (valor) {
                        if (valor != null) setState(() => _categoria = valor);
                      },
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: _elegirFecha,
                      borderRadius: BorderRadius.circular(12),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Fecha',
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        child: Text(formatearFecha(_fecha)),
                      ),
                    ),
                    const SizedBox(height: 32),
                    FilledButton.icon(
                      onPressed: _guardar,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: const Icon(Icons.check),
                      label: Text(
                        _esEdicion ? 'Guardar cambios' : 'Guardar gasto',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}