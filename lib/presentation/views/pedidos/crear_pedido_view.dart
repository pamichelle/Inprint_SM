
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/archivo_adjunto.dart';
import '../../../domain/entities/detalle_pedido.dart';
import '../../../domain/entities/pedido.dart';
import '../../viewmodels/pedidos_viewmodel.dart';
import '../../viewmodels/servicios_viewmodel.dart';

/// Un archivo ya elegido por la usuaria, con sus bytes ya leídos (en la
/// versión nueva de file_picker, el archivo en sí ya no guarda los
/// bytes ni el tamaño directamente: hay que leerlos aparte).
class _ArchivoElegido {
  final String nombre;
  final Uint8List bytes;

  const _ArchivoElegido({required this.nombre, required this.bytes});
}


class CrearPedidoView extends StatefulWidget {
  final PedidosViewModel viewModel;
  final ServiciosViewModel serviciosViewModel;
  final String nombreCliente;
  final String correoCliente;
  final String? servicioInicial;

  const CrearPedidoView({
    super.key,
    required this.viewModel,
    required this.serviciosViewModel,
    required this.nombreCliente,
    required this.correoCliente,
    this.servicioInicial,
  });

  @override
  State<CrearPedidoView> createState() => _CrearPedidoViewState();
}


class _CrearPedidoViewState extends State<CrearPedidoView> {
  final _formKeyDetalle = GlobalKey<FormState>();

  final _cantidadController = TextEditingController();
  final _especificacionesController = TextEditingController();
  final _comentariosController = TextEditingController();

  final List<String> _tamanos = [
    'Carta (21 x 28 cm)',
    'Media carta',
    'Oficio',
    'Personalizado',
  ];

  final List<String> _materiales = [
    'Couché',
    'Opalina',
    'Bond',
    'Vinil',
    'Otro',
  ];

  final List<String> _acabados = [
    'Sin acabado',
    'Brillante',
    'Mate',
    'Laminado',
  ];

  String? _servicioSeleccionado;
  String? _tamanoSeleccionado;
  String? _materialSeleccionado;
  String? _acabadoSeleccionado;
  DateTime? _fechaEntrega;

  final List<DetallePedido> _detalles = [];

  /// Archivos ya elegidos (todavía no subidos: se suben al registrar
  /// el pedido, porque hasta ese momento no existe el id del pedido).
  final List<_ArchivoElegido> _archivosElegidos = [];
  String? _errorArchivo;

  String? _errorDetalles;

  @override
  void initState() {
    super.initState();
    _servicioSeleccionado = widget.servicioInicial;
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    _especificacionesController.dispose();
    _comentariosController.dispose();
    super.dispose();
  }

  void _agregarDetalle() {
    if (!_formKeyDetalle.currentState!.validate()) {
      return;
    }

    setState(() {
      _detalles.add(
        DetallePedido(
          servicio: _servicioSeleccionado!,
          cantidad: int.parse(_cantidadController.text.trim()),
          tamano: _tamanoSeleccionado!,
          material: _materialSeleccionado!,
          acabado: _acabadoSeleccionado!,
          especificaciones: _especificacionesController.text.trim(),
        ),
      );

      _errorDetalles = null;
      _cantidadController.clear();
      _especificacionesController.clear();
      _servicioSeleccionado = null;
      _tamanoSeleccionado = null;
      _materialSeleccionado = null;
      _acabadoSeleccionado = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Detalle agregado al pedido.')),
    );
  }

  void _quitarDetalle(int index) {
    setState(() => _detalles.removeAt(index));
  }

  Future<void> _elegirArchivo() async {
    setState(() => _errorArchivo = null);

    final PlatformFile? archivo;
    try {
      archivo = await FilePicker.pickFile();
    } catch (_) {
      setState(() {
        _errorArchivo = 'No se pudo abrir el selector de archivos.';
      });
      return;
    }

    if (archivo == null) {
      return;
    }

    final Uint8List bytes;
    try {
      bytes = await archivo.readAsBytes();
    } catch (_) {
      setState(() {
        _errorArchivo = 'No se pudo leer ese archivo. Intenta con otro.';
      });
      return;
    }

    if (bytes.lengthInBytes > tamanoMaximoArchivoBytes) {
      final maxMb = tamanoMaximoArchivoBytes / (1024 * 1024);
      setState(() {
        _errorArchivo =
            '"${archivo!.name}" pesa demasiado. El máximo permitido es '
            '${maxMb.toStringAsFixed(0)} MB.';
      });
      return;
    }

    setState(() {
      _archivosElegidos.add(
        _ArchivoElegido(nombre: archivo!.name, bytes: bytes),
      );
    });
  }

  String _tamanoLegible(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _elegirFechaEntrega() async {
    final seleccionada = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 3)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (seleccionada != null) {
      setState(() => _fechaEntrega = seleccionada);
    }
  }

  bool _enviando = false;

  Future<void> _registrarPedido() async {
    if (_detalles.isEmpty) {
      setState(() {
        _errorDetalles =
            'Agrega al menos un detalle (servicio, cantidad, etc.) antes '
            'de registrar el pedido.';
      });
      return;
    }

    setState(() => _enviando = true);

    final Pedido pedido;
    try {
      pedido = await widget.viewModel.agregarPedido(
        nombreCliente: widget.nombreCliente,
        correoCliente: widget.correoCliente,
        detalles: _detalles,
        comentarios: _comentariosController.text,
        fechaEntregaDeseada: _fechaEntrega,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _enviando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo registrar el pedido. Intenta de nuevo.'),
        ),
      );
      return;
    }

    var huboErrorDeArchivo = false;
    for (final archivo in _archivosElegidos) {
      final error = await widget.viewModel.subirArchivo(
        pedidoId: pedido.id,
        nombre: archivo.nombre,
        bytes: archivo.bytes,
      );
      if (error != null) {
        huboErrorDeArchivo = true;
      }
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          huboErrorDeArchivo
              ? '¡Tu pedido #${pedido.numero} se registró, pero uno o más '
                  'archivos no se pudieron subir!'
              : '¡Tu pedido #${pedido.numero} se registró correctamente!',
        ),
        backgroundColor:
            huboErrorDeArchivo ? Colors.orange : AppTheme.morado,
      ),
    );

    Navigator.pop(context);
  }

  Widget _tituloCampo(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppTheme.texto,
        ),
      ),
    );
  }

  Widget _crearSelector({
    required String titulo,
    required String pista,
    required String? valor,
    required List<String> opciones,
    required ValueChanged<String?> alCambiar,
    required IconData icono,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _tituloCampo(titulo),
        DropdownButtonFormField<String>(
          initialValue: valor,
          isExpanded: true,
          decoration: InputDecoration(
            hintText: pista,
            prefixIcon: Icon(icono),
          ),
          items: opciones.map((opcion) {
            return DropdownMenuItem<String>(
              value: opcion,
              child: Text(
                opcion,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: alCambiar,
          validator: (valor) {
            if (valor == null || valor.isEmpty) {
              return 'Selecciona una opción';
            }
            return null;
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final servicios = widget.serviciosViewModel.serviciosActivos;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Nuevo pedido',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            // Encabezado
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppTheme.rosa,
                    AppTheme.morado,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.print_outlined,
                    color: Colors.white,
                    size: 36,
                  ),
                  SizedBox(height: 12),
                  Text(
                    '¡Hagamos realidad tu idea!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Agrega uno o más productos a tu pedido.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            // ---- Formulario para agregar un detalle ----
            Form(
              key: _formKeyDetalle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _crearSelector(
                    titulo: 'Tipo de producto',
                    pista: 'Selecciona un servicio',
                    valor: _servicioSeleccionado,
                    opciones: servicios.map((s) => s.nombre).toList(),
                    icono: Icons.category_outlined,
                    alCambiar: (valor) {
                      setState(() => _servicioSeleccionado = valor);
                    },
                  ),
                  const SizedBox(height: 22),
                  _tituloCampo('Cantidad'),
                  TextFormField(
                    controller: _cantidadController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Ej. 100',
                      prefixIcon: Icon(Icons.numbers_outlined),
                      suffixText: 'piezas',
                    ),
                    validator: (valor) {
                      final cantidad = int.tryParse(valor?.trim() ?? '');

                      if (cantidad == null || cantidad <= 0) {
                        return 'Ingresa una cantidad válida';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 22),
                  _crearSelector(
                    titulo: 'Tamaño',
                    pista: 'Selecciona el tamaño',
                    valor: _tamanoSeleccionado,
                    opciones: _tamanos,
                    icono: Icons.straighten_outlined,
                    alCambiar: (valor) {
                      setState(() => _tamanoSeleccionado = valor);
                    },
                  ),
                  const SizedBox(height: 22),
                  _crearSelector(
                    titulo: 'Material',
                    pista: 'Selecciona el material',
                    valor: _materialSeleccionado,
                    opciones: _materiales,
                    icono: Icons.layers_outlined,
                    alCambiar: (valor) {
                      setState(() => _materialSeleccionado = valor);
                    },
                  ),
                  const SizedBox(height: 22),
                  _crearSelector(
                    titulo: 'Acabado',
                    pista: 'Selecciona el acabado',
                    valor: _acabadoSeleccionado,
                    opciones: _acabados,
                    icono: Icons.auto_awesome_outlined,
                    alCambiar: (valor) {
                      setState(() => _acabadoSeleccionado = valor);
                    },
                  ),
                  const SizedBox(height: 22),
                  _tituloCampo('Especificaciones (opcional)'),
                  TextFormField(
                    controller: _especificacionesController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Colores, referencias, detalles extra...',
                      prefixIcon: Icon(Icons.notes_outlined),
                    ),
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: _agregarDetalle,
                    icon: const Icon(Icons.add),
                    label: const Text('Agregar producto al pedido'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      foregroundColor: AppTheme.morado,
                      side: const BorderSide(color: AppTheme.morado),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            // ---- Lista de detalles agregados ----
            _tituloCampo('Productos en este pedido (${_detalles.length})'),
            if (_detalles.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE8E1E5)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Todavía no has agregado ningún producto.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
              )
            else
              ..._detalles.asMap().entries.map((entrada) {
                final index = entrada.key;
                final d = entrada.value;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFE8E1E5)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${d.servicio} · ${d.cantidad} piezas',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${d.tamano} · ${d.material} · ${d.acabado}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _quitarDetalle(index),
                        icon: const Icon(Icons.delete_outline,
                            color: AppTheme.rosa),
                      ),
                    ],
                  ),
                );
              }),
            if (_errorDetalles != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorDetalles!,
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
            ],

            const SizedBox(height: 26),

            // Fecha de entrega deseada
            _tituloCampo('Fecha de entrega deseada (opcional)'),
            InkWell(
              onTap: _elegirFechaEntrega,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE8E1E5)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event_outlined, color: AppTheme.morado),
                    const SizedBox(width: 12),
                    Text(
                      _fechaEntrega == null
                          ? 'Selecciona una fecha'
                          : '${_fechaEntrega!.day}/${_fechaEntrega!.month}/${_fechaEntrega!.year}',
                    ),
                    const Spacer(),
                    if (_fechaEntrega != null)
                      IconButton(
                        tooltip: 'Quitar fecha',
                        onPressed: () => setState(() => _fechaEntrega = null),
                        icon: const Icon(Icons.close, size: 18),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Archivo adjunto (subida real a Supabase Storage)
            _tituloCampo('Adjuntar archivos (opcional)'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: const Color(0xFFE8E1E5),
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  OutlinedButton.icon(
                    onPressed: _elegirArchivo,
                    icon: const Icon(Icons.attach_file),
                    label: const Text('Elegir archivo'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 44),
                      foregroundColor: AppTheme.morado,
                      side: const BorderSide(color: AppTheme.morado),
                    ),
                  ),
                  if (_errorArchivo != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _errorArchivo!,
                      style: const TextStyle(color: Colors.red, fontSize: 13),
                    ),
                  ],
                  if (_archivosElegidos.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ..._archivosElegidos.map(
                      (archivo) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.insert_drive_file_outlined),
                        title: Text(archivo.nombre),
                        subtitle: Text(
                          _tamanoLegible(archivo.bytes.lengthInBytes),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => setState(
                            () => _archivosElegidos.remove(archivo),
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  const Text(
                    'Tamaño máximo por archivo: 10 MB.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Comentarios
            _tituloCampo('Comentarios adicionales'),
            TextFormField(
              controller: _comentariosController,
              maxLines: 4,
              maxLength: 300,
              decoration: const InputDecoration(
                hintText: 'Agrega indicaciones para tu pedido...',
                prefixIcon: Icon(Icons.description_outlined),
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 10),

            // Registrar pedido
            ElevatedButton.icon(
              onPressed: _enviando ? null : _registrarPedido,
              icon: _enviando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle_outline),
              label: Text(_enviando ? 'Registrando...' : 'Registrar pedido'),
            ),

            const SizedBox(height: 12),

            // Cancelar
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                foregroundColor: AppTheme.rosa,
                side: const BorderSide(color: AppTheme.rosa),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Cancelar'),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
