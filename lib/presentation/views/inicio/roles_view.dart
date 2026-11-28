import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/rol.dart';
import '../../viewmodels/roles_viewmodel.dart';

class RolesView extends StatefulWidget {
  final RolesViewModel viewModel;

  const RolesView({super.key, required this.viewModel});

  @override
  State<RolesView> createState() => _RolesViewState();
}

class _RolesViewState extends State<RolesView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.cargarRoles();
  }

  void _abrirFormulario(Rol rol) {
    final etiquetaController = TextEditingController(text: rol.etiqueta);
    final descripcionController =
        TextEditingController(text: rol.descripcion);

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(rol.etiqueta),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: etiquetaController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del rol (como se ve en la app)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descripcionController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              const SizedBox(height: 10),
              const Text(
                'La clave interna de los 3 roles del sistema es fija (para '
                'que no se rompan los permisos), pero el nombre que se ve '
                'en la app sí puede cambiarse.',
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                widget.viewModel.editarRol(
                  rol,
                  etiqueta: etiquetaController.text,
                  descripcion: descripcionController.text,
                );
                Navigator.pop(dialogContext);
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final roles = widget.viewModel.roles;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Roles',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  onChanged: widget.viewModel.buscar,
                  decoration: const InputDecoration(
                    hintText: 'Buscar rol...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              Expanded(
                child: roles.isEmpty
                    ? const Center(child: Text('No se encontraron roles.'))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: roles.length,
                        itemBuilder: (context, index) {
                          final rol = roles[index];
                          final asociados =
                              widget.viewModel.usuariosAsociados(rol);

                          return Card(
                            color: Colors.white,
                            elevation: 0,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(
                                color: Color(0xFFE8E1E5),
                              ),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(14),
                              onTap: () => _abrirFormulario(rol),
                              leading: CircleAvatar(
                                backgroundColor:
                                    AppTheme.morado.withValues(alpha: 0.12),
                                child: const Icon(
                                  Icons.verified_user_outlined,
                                  color: AppTheme.morado,
                                ),
                              ),
                              title: Text(
                                rol.etiqueta,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(rol.descripcion),
                                    const SizedBox(height: 6),
                                    Text(
                                      '$asociados usuario(s) asociado(s)',
                                      style: const TextStyle(
                                        color: AppTheme.rosa,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              trailing: const Icon(
                                Icons.edit_outlined,
                                color: Colors.black38,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
