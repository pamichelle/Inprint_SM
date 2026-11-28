
import 'package:flutter/material.dart';

import '../../../domain/entities/usuario.dart';
import '../../viewmodels/registro_viewmodel.dart';
import '../../viewmodels/roles_viewmodel.dart';
import 'usuario_formulario_view.dart';

class UsuariosView extends StatefulWidget {
  final RegistroViewModel viewModel;
  final RolesViewModel rolesViewModel;

  const UsuariosView({
    super.key,
    required this.viewModel,
    required this.rolesViewModel,
  });

  @override
  State<UsuariosView> createState() => _UsuariosViewState();
}

class _UsuariosViewState extends State<UsuariosView> {
  String _busqueda = '';
  RolUsuario? _rolFiltro;
  bool? _activoFiltro;

  @override
  void initState() {
    super.initState();
    widget.viewModel.cargarUsuarios();
    widget.rolesViewModel.cargarRoles();
  }

  Future<void> _abrirFormulario(Usuario usuario) async {
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => UsuarioFormularioView(
          viewModel: widget.viewModel,
          rolesViewModel: widget.rolesViewModel,
          usuarioExistente: usuario,
        ),
      ),
    );

    if (guardado == true && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([widget.viewModel, widget.rolesViewModel]),
      builder: (context, _) {
        final usuariosFiltrados = widget.viewModel.buscarUsuarios(
          texto: _busqueda,
          rolFiltro: _rolFiltro,
          activoFiltro: _activoFiltro,
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Usuarios',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  onChanged: (valor) => setState(() => _busqueda = valor),
                  decoration: const InputDecoration(
                    hintText: 'Buscar por nombre o correo...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<RolUsuario?>(
                        initialValue: _rolFiltro,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Rol',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('Todos'),
                          ),
                          ...RolUsuario.values.map((rol) {
                            return DropdownMenuItem(
                              value: rol,
                              child:
                                  Text(widget.rolesViewModel.etiquetaDe(rol)),
                            );
                          }),
                        ],
                        onChanged: (valor) =>
                            setState(() => _rolFiltro = valor),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<bool?>(
                        initialValue: _activoFiltro,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Estado',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(value: null, child: Text('Todos')),
                          DropdownMenuItem(value: true, child: Text('Activos')),
                          DropdownMenuItem(
                            value: false,
                            child: Text('Inactivos'),
                          ),
                        ],
                        onChanged: (valor) =>
                            setState(() => _activoFiltro = valor),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    const Icon(
                      Icons.people_outline,
                      color: Color(0xFFEE1A80),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Usuarios registrados: ${widget.viewModel.usuarios.length}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: usuariosFiltrados.isEmpty
                    ? Center(
                        child: Text(
                          widget.viewModel.usuarios.isEmpty
                              ? 'Todavía no hay usuarios registrados.'
                              : 'No se encontraron usuarios.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: usuariosFiltrados.length,
                        itemBuilder: (context, index) {
                          final usuario = usuariosFiltrados[index];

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
                              onTap: () => _abrirFormulario(usuario),
                              leading: CircleAvatar(
                                backgroundColor: usuario.activo
                                    ? const Color(0xFFFFE1EF)
                                    : Colors.grey.shade300,
                                child: Icon(
                                  Icons.person_outline,
                                  color: usuario.activo
                                      ? const Color(0xFFEE1A80)
                                      : Colors.grey.shade600,
                                ),
                              ),
                              title: Text(
                                usuario.nombreCompleto,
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
                                    Text(usuario.correo),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Tel: ${usuario.telefono.isEmpty ? 'N/D' : usuario.telefono}'
                                      ' · Registrado: '
                                      '${usuario.fechaRegistro.day}/'
                                      '${usuario.fechaRegistro.month}/'
                                      '${usuario.fechaRegistro.year}',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 8,
                                      children: [
                                        Text(
                                          'Rol: '
                                          '${widget.rolesViewModel.etiquetaDe(usuario.rol)}',
                                          style: const TextStyle(
                                            color: Color(0xFF9D35E5),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          usuario.activo
                                              ? 'Activo'
                                              : 'Inactivo',
                                          style: TextStyle(
                                            color: usuario.activo
                                                ? Colors.green
                                                : Colors.red,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              trailing: Switch(
                                value: usuario.activo,
                                onChanged: (valor) {
                                  widget.viewModel.cambiarEstadoActivo(
                                    usuario.id,
                                    valor,
                                  );
                                },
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
