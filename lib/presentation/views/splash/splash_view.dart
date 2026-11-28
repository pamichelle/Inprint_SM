
import 'package:flutter/material.dart';

import '../../../domain/entities/usuario.dart';
import '../../viewmodels/app_dependencies.dart';
import '../auth/login_view.dart';
import '../inicio/navegacion_cliente_view.dart';
import '../inicio/navegacion_admin_view.dart';

class SplashView extends StatefulWidget {
  final AppDependencies deps;

  const SplashView({
    super.key,
    required this.deps,
  });

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    _inicializar();
  }

  Future<void> _inicializar() async {
    // Tiempo mínimo para que se alcance a ver el logo, y para dar
    // tiempo a que Supabase responda.
    final espera = Future.delayed(const Duration(milliseconds: 1200));

    Usuario? usuario;
    try {
      usuario = await widget.deps.loginViewModel.recuperarSesion();

      // Precarga el catálogo de servicios y roles (necesarios en ambos
      // flujos); el resto se recarga ya dentro de cada pantalla.
      await Future.wait([
        widget.deps.serviciosViewModel.cargarServicios(),
        widget.deps.rolesViewModel.cargarRoles(),
        if (usuario != null) ...[
          widget.deps.pedidosViewModel.cargarPedidos(),
          widget.deps.cotizacionesViewModel.cargarCotizaciones(),
          widget.deps.notificacionesViewModel.cargarNotificaciones(),
          widget.deps.registroViewModel.cargarUsuarios(),
        ],
      ]);
    } catch (_) {
      // Sin internet o Supabase no configurado: seguimos al login, que
      // mostrará el error correspondiente al intentar entrar.
    }

    await espera;

    if (!mounted) return;

    if (usuario == null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => LoginView(deps: widget.deps),
        ),
      );
      return;
    }

    final Widget pantalla = usuario.rol == RolUsuario.cliente
        ? NavegacionClienteView(usuario: usuario, deps: widget.deps)
        : NavegacionAdminView(usuario: usuario, deps: widget.deps);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => pantalla),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF6F0),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/InPrintLOGO.jpeg',
              width: 260,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(
              color: Color(0xFFEE1A80),
            ),
          ],
        ),
      ),
    );
  }
}
