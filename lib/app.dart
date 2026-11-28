
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';

import 'data/repositories/usuario_repository_impl.dart';
import 'data/repositories/pedido_repository_impl.dart';
import 'data/repositories/servicio_repository_impl.dart';
import 'data/repositories/cotizacion_repository_impl.dart';
import 'data/repositories/notificacion_repository_impl.dart';
import 'data/repositories/rol_repository_impl.dart';

import 'domain/usecases/iniciar_sesion_usecase.dart';

import 'presentation/viewmodels/app_dependencies.dart';
import 'presentation/viewmodels/login_viewmodel.dart';
import 'presentation/viewmodels/registro_viewmodel.dart';
import 'presentation/viewmodels/recuperacion_viewmodel.dart';
import 'presentation/viewmodels/pedidos_viewmodel.dart';
import 'presentation/viewmodels/servicios_viewmodel.dart';
import 'presentation/viewmodels/cotizaciones_viewmodel.dart';
import 'presentation/viewmodels/notificaciones_viewmodel.dart';
import 'presentation/viewmodels/roles_viewmodel.dart';

import 'presentation/views/splash/splash_view.dart';

class InPrintApp extends StatelessWidget {
  InPrintApp({super.key});

  // ---- Repositorios: hablan con Supabase (ver supabase/esquema.sql) ----
  final _usuarioRepository = UsuarioRepositoryImpl();
  final _pedidoRepository = PedidoRepositoryImpl();
  final _servicioRepository = ServicioRepositoryImpl();
  final _cotizacionRepository = CotizacionRepositoryImpl();
  final _notificacionRepository = NotificacionRepositoryImpl();
  final _rolRepository = RolRepositoryImpl();

  // ---- Viewmodels, agrupados en AppDependencies ----
  late final AppDependencies deps = AppDependencies(
    loginViewModel: LoginViewModel(
      IniciarSesionUseCase(_usuarioRepository),
      _usuarioRepository,
    ),
    registroViewModel: RegistroViewModel(_usuarioRepository),
    recuperacionViewModel: RecuperacionViewModel(),
    pedidosViewModel: PedidosViewModel(
      _pedidoRepository,
      _notificacionRepository,
    ),
    serviciosViewModel: ServiciosViewModel(_servicioRepository),
    cotizacionesViewModel: CotizacionesViewModel(
      _cotizacionRepository,
      _pedidoRepository,
      _notificacionRepository,
    ),
    notificacionesViewModel: NotificacionesViewModel(
      _notificacionRepository,
    ),
    rolesViewModel: RolesViewModel(_rolRepository, _usuarioRepository),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InPrint',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: SplashView(deps: deps),
    );
  }
}
