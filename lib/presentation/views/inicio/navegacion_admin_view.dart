import 'package:flutter/material.dart';

import '../../../core/config/notificaciones_locales.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/usuario.dart';
import '../../viewmodels/app_dependencies.dart';

import 'dashboard_view.dart';
import 'mi_cuenta_view.dart';
import 'notificaciones_view.dart';
import '../pedidos/pedidos_view.dart';
import '../pedidos/servicios_view.dart';

/// Navegación mínima común (Dashboard, Pedidos, Servicios, Notificaciones,
/// Perfil) para operador y administrador.
class NavegacionAdminView extends StatefulWidget {
  final Usuario usuario;
  final AppDependencies deps;

  const NavegacionAdminView({
    super.key,
    required this.usuario,
    required this.deps,
  });

  @override
  State<NavegacionAdminView> createState() => _NavegacionAdminViewState();
}

class _NavegacionAdminViewState extends State<NavegacionAdminView> {
  int _indiceSeleccionado = 0;

  @override
  void initState() {
    super.initState();
    NotificacionesLocales.escucharParaCorreo(widget.usuario.correo);
  }

  @override
  void dispose() {
    NotificacionesLocales.detener();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deps = widget.deps;

    final pantallas = [
      DashboardView(
        usuario: widget.usuario,
        deps: deps,
      ),
      Scaffold(
        appBar: AppBar(title: const Text('Pedidos')),
        body: SafeArea(
          child: PedidosView(
            viewModel: deps.pedidosViewModel,
            cotizacionesViewModel: deps.cotizacionesViewModel,
          ),
        ),
      ),
      ServiciosView(
        viewModel: deps.serviciosViewModel,
        esAdmin: true,
      ),
      NotificacionesView(
        viewModel: deps.notificacionesViewModel,
        pedidosViewModel: deps.pedidosViewModel,
        cotizacionesViewModel: deps.cotizacionesViewModel,
        correoUsuario: widget.usuario.correo,
        esCliente: false,
      ),
      Scaffold(
        appBar: AppBar(title: const Text('Mi cuenta')),
        body: SafeArea(
          child: MiCuentaView(
            usuario: deps.loginViewModel.usuarioAutenticado ?? widget.usuario,
            registroViewModel: deps.registroViewModel,
            loginViewModel: deps.loginViewModel,
            rolesViewModel: deps.rolesViewModel,
          ),
        ),
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _indiceSeleccionado,
        children: pantallas,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceSeleccionado,
        onDestinationSelected: (indice) {
          setState(() => _indiceSeleccionado = indice);
        },
        backgroundColor: Colors.white,
        indicatorColor: AppTheme.rosa.withValues(alpha: 0.14),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Pedidos',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category_rounded),
            label: 'Servicios',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_none_rounded),
            selectedIcon: Icon(Icons.notifications_rounded),
            label: 'Avisos',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}