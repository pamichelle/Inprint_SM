import 'login_viewmodel.dart';
import 'registro_viewmodel.dart';
import 'recuperacion_viewmodel.dart';
import 'pedidos_viewmodel.dart';
import 'servicios_viewmodel.dart';
import 'cotizaciones_viewmodel.dart';
import 'notificaciones_viewmodel.dart';
import 'roles_viewmodel.dart';

/// Agrupa todos los viewmodels de la app para no tener que ir pasando
/// uno por uno a través de cada pantalla. Se crea una sola vez en
/// [InPrintApp] y se comparte por toda la navegación.
class AppDependencies {
  final LoginViewModel loginViewModel;
  final RegistroViewModel registroViewModel;
  final RecuperacionViewModel recuperacionViewModel;
  final PedidosViewModel pedidosViewModel;
  final ServiciosViewModel serviciosViewModel;
  final CotizacionesViewModel cotizacionesViewModel;
  final NotificacionesViewModel notificacionesViewModel;
  final RolesViewModel rolesViewModel;

  const AppDependencies({
    required this.loginViewModel,
    required this.registroViewModel,
    required this.recuperacionViewModel,
    required this.pedidosViewModel,
    required this.serviciosViewModel,
    required this.cotizacionesViewModel,
    required this.notificacionesViewModel,
    required this.rolesViewModel,
  });
}
