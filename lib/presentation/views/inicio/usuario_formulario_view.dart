import 'package:flutter/material.dart';

import '../../../domain/entities/usuario.dart';
import '../../viewmodels/registro_viewmodel.dart';
import '../../viewmodels/roles_viewmodel.dart';

/// Edición de un usuario YA registrado (nombre, apellidos, teléfono, rol
/// y estado activo/inactivo). Las cuentas nuevas se crean solas desde la
/// pantalla pública de registro (siempre como "cliente"); un
/// administrador solo puede subirles el rol o desactivarlas aquí. Esto
/// es intencional: crear cuentas con contraseña desde la app requeriría
/// exponer una llave de administrador de Supabase, lo cual es inseguro.
class UsuarioFormularioView extends StatefulWidget {
  final RegistroViewModel viewModel;
  final RolesViewModel rolesViewModel;
  final Usuario usuarioExistente;

  const UsuarioFormularioView({
    super.key,
    required this.viewModel,
    required this.rolesViewModel,
    required this.usuarioExistente,
  });

  @override
  State<UsuarioFormularioView> createState() => _UsuarioFormularioViewState();
}

class _UsuarioFormularioViewState extends State<UsuarioFormularioView> {
  final _formKey = GlobalKey<FormState>();

  late final _nombreController =
      TextEditingController(text: widget.usuarioExistente.nombre);
  late final _apellidosController =
      TextEditingController(text: widget.usuarioExistente.apellidos);
  late final _telefonoController =
      TextEditingController(text: widget.usuarioExistente.telefono);

  late RolUsuario _rol = widget.usuarioExistente.rol;
  late bool _activo = widget.usuarioExistente.activo;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.rolesViewModel.cargarRoles();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidosController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  /// Si se está subiendo el rol a operador o administrador, pide
  /// confirmación explícita antes de dejar continuar.
  Future<bool> _confirmarSiEsOtorgamientoDeCargo(RolUsuario nuevoRol) async {
    final yaTeniaCargo = widget.usuarioExistente.rol == RolUsuario.operador ||
        widget.usuarioExistente.rol == RolUsuario.administrador;
    final vaATenerCargo = nuevoRol == RolUsuario.operador ||
        nuevoRol == RolUsuario.administrador;

    // Solo se pregunta cuando se le ESTÁ DANDO un cargo nuevo (no al
    // quitárselo, y no si ya lo tenía).
    if (!vaATenerCargo || yaTeniaCargo) {
      return true;
    }

    final etiqueta = widget.rolesViewModel.etiquetaDe(nuevoRol);

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('¿Estás seguro?'),
          content: Text(
            'Estás a punto de otorgarle el cargo de "$etiqueta" a '
            '${widget.usuarioExistente.nombreCompleto}. Esta persona '
            'tendrá acceso a funciones administrativas de la app. '
            '¿Deseas continuar?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Sí, otorgar cargo'),
            ),
          ],
        );
      },
    );

    return confirmado ?? false;
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final puedeContinuar = await _confirmarSiEsOtorgamientoDeCargo(_rol);
    if (!puedeContinuar || !mounted) {
      return;
    }

    final error = widget.viewModel.guardarUsuarioAdmin(
      usuarioExistente: widget.usuarioExistente,
      nombre: _nombreController.text,
      apellidos: _apellidosController.text,
      correo: widget.usuarioExistente.correo,
      telefono: _telefonoController.text,
      rol: _rol,
      activo: _activo,
    );

    if (error != null) {
      setState(() => _error = error);
      return;
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.rolesViewModel,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Editar usuario',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  TextFormField(
                    initialValue: widget.usuarioExistente.correo,
                    enabled: false,
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _nombreController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre(s)',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _apellidosController,
                    decoration: const InputDecoration(
                      labelText: 'Apellidos',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _telefonoController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono',
                      prefixIcon: Icon(Icons.phone_outlined),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Rol',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<RolUsuario>(
                    initialValue: _rol,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.verified_user_outlined),
                    ),
                    items: RolUsuario.values.map((rol) {
                      return DropdownMenuItem(
                        value: rol,
                        child: Text(widget.rolesViewModel.etiquetaDe(rol)),
                      );
                    }).toList(),
                    onChanged: (valor) {
                      if (valor != null) setState(() => _rol = valor);
                    },
                  ),
                  const SizedBox(height: 14),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Cuenta activa'),
                    subtitle: const Text(
                      'Una cuenta inactiva no puede iniciar sesión.',
                    ),
                    value: _activo,
                    onChanged: (valor) => setState(() => _activo = valor),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 22),
                  ElevatedButton(
                    onPressed: _guardar,
                    child: const Text('Guardar cambios'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
