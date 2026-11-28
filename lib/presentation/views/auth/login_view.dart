
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/usuario.dart';

import '../../viewmodels/app_dependencies.dart';

import '../inicio/navegacion_cliente_view.dart';
import '../inicio/navegacion_admin_view.dart';
import 'registro_view.dart';
import 'recuperar_acceso_view.dart';

class LoginView extends StatefulWidget {
  final AppDependencies deps;

  const LoginView({
    super.key,
    required this.deps,
  });

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();

  Future<void> _iniciarSesion() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final correcto = await widget.deps.loginViewModel.iniciarSesion();

    if (!mounted) return;

    if (!correcto) {
      setState(() {});
      return;
    }

    final usuario = widget.deps.loginViewModel.usuarioAutenticado;

    if (usuario == null) {
      return;
    }

    // Catálogos y datos que el resto de la app espera ya cargados.
    await Future.wait([
      widget.deps.serviciosViewModel.cargarServicios(),
      widget.deps.rolesViewModel.cargarRoles(),
      widget.deps.pedidosViewModel.cargarPedidos(),
      widget.deps.cotizacionesViewModel.cargarCotizaciones(),
      widget.deps.notificacionesViewModel.cargarNotificaciones(),
      widget.deps.registroViewModel.cargarUsuarios(),
    ]);

    if (!mounted) return;

    final Widget pantalla;

    if (usuario.rol == RolUsuario.cliente) {
      pantalla = NavegacionClienteView(
        usuario: usuario,
        deps: widget.deps,
      );
    } else {
      pantalla = NavegacionAdminView(
        usuario: usuario,
        deps: widget.deps,
      );
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => pantalla),
    );
  }

  void _abrirRegistro() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RegistroView(
          viewModel: widget.deps.registroViewModel,
        ),
      ),
    );
  }

  void _abrirRecuperarAcceso() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecuperarAccesoView(
          viewModel: widget.deps.recuperacionViewModel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.deps.loginViewModel,
      builder: (context, _) {
        final viewModel = widget.deps.loginViewModel;

        return Scaffold(
          backgroundColor: AppTheme.fondo,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 25),


Image.asset(
  'assets/images/InPrintLOGO.jpeg',
  height: 100,
  fit: BoxFit.contain,
),


                      const SizedBox(height: 15),

                      const Text(
                        'InPrint',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.rosa,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Tus ideas, impresas.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                        ),
                      ),

                      const SizedBox(height: 35),

                      const Text(
                        'Iniciar sesión',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.texto,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Ingresa tus datos para continuar.',
                        style: TextStyle(
                          color: Colors.black54,
                        ),
                      ),

                      const SizedBox(height: 25),

                      TextFormField(
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        onChanged: viewModel.cambiarCorreo,
                        decoration: InputDecoration(
                          labelText: 'Correo electrónico',
                          prefixIcon: const Icon(
                            Icons.email_outlined,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Color(0xFFE8E1E5),
                            ),
                          ),
                        ),
                        validator: (valor) {
                          if (valor == null || valor.trim().isEmpty) {
                            return 'Ingresa tu correo electrónico.';
                          }

                          if (!valor.contains('@') ||
                              !valor.contains('.')) {
                            return 'Ingresa un correo válido.';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      TextFormField(
                        obscureText: viewModel.ocultarContrasena,
                        onChanged: viewModel.cambiarContrasena,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _iniciarSesion(),
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                          ),
                          suffixIcon: IconButton(
                            onPressed:
                                viewModel.cambiarVisibilidadContrasena,
                            icon: Icon(
                              viewModel.ocultarContrasena
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: Color(0xFFE8E1E5),
                            ),
                          ),
                        ),
                        validator: (valor) {
                          if (valor == null || valor.isEmpty) {
                            return 'Ingresa tu contraseña.';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 10),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _abrirRecuperarAcceso,
                          child: const Text(
                            '¿Olvidaste tu contraseña?',
                            style: TextStyle(
                              color: AppTheme.morado,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      if (viewModel.error != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          viewModel.error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 13,
                          ),
                        ),
                      ],

                      const SizedBox(height: 15),

                      ElevatedButton(
                        onPressed:
                            viewModel.cargando ? null : _iniciarSesion,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.rosa,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(
                            double.infinity,
                            52,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: viewModel.cargando
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Entrar',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),

                      const SizedBox(height: 18),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Flexible(
                            child: Text(
                              '¿No tienes una cuenta?',
                              style: TextStyle(
                                color: Colors.black54,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _abrirRegistro,
                            child: const Text(
                              'Regístrate',
                              style: TextStyle(
                                color: AppTheme.rosa,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
