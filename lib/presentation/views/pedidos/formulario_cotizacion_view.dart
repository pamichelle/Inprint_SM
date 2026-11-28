import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/pedido.dart';
import '../../viewmodels/cotizaciones_viewmodel.dart';

class FormularioCotizacionView extends StatefulWidget {
  final CotizacionesViewModel viewModel;
  final Pedido pedido;

  const FormularioCotizacionView({
    super.key,
    required this.viewModel,
    required this.pedido,
  });

  @override
  State<FormularioCotizacionView> createState() =>
      _FormularioCotizacionViewState();
}

class _FormularioCotizacionViewState extends State<FormularioCotizacionView> {
  final _formKey = GlobalKey<FormState>();
  final _precioController = TextEditingController();
  final _observacionesController = TextEditingController();

  @override
  void dispose() {
    _precioController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  bool _enviando = false;

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _enviando = true);

    final exito = await widget.viewModel.crearCotizacion(
      pedido: widget.pedido,
      precioEstimado: double.parse(_precioController.text.trim()),
      observaciones: _observacionesController.text,
    );

    if (!mounted) return;

    if (exito) {
      Navigator.pop(context, true);
    } else {
      setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Preparar cotización',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              Text(
                'Pedido #${widget.pedido.numero}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.texto,
                ),
              ),
              const SizedBox(height: 4),
              Text('Cliente: ${widget.pedido.nombreCliente}'),
              const SizedBox(height: 22),
              TextFormField(
                controller: _precioController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Precio estimado (MXN)',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (valor) {
                  final numero = double.tryParse(valor?.trim() ?? '');
                  if (numero == null || numero <= 0) {
                    return 'Ingresa un precio válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _observacionesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Observaciones',
                  prefixIcon: Icon(Icons.notes_outlined),
                  alignLabelWithHint: true,
                ),
              ),
              if (widget.viewModel.error != null) ...[
                const SizedBox(height: 12),
                Text(
                  widget.viewModel.error!,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _enviando ? null : _enviar,
                icon: _enviando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_outlined),
                label: Text(
                  _enviando ? 'Enviando...' : 'Enviar cotización al cliente',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
