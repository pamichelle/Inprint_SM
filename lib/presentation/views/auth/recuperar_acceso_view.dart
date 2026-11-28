import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../viewmodels/recuperacion_viewmodel.dart';

class RecuperarAccesoView extends StatefulWidget {
  final RecuperacionViewModel viewModel;

  const RecuperarAccesoView({
    super.key,
    required this.viewModel,
  });

  @override
  State<RecuperarAccesoView> createState() => _RecuperarAccesoViewState();
}

class _RecuperarAccesoViewState extends State<RecuperarAccesoView> {
  final _correoController = TextEditingController();
  final _codigoController = TextEditingController();
  final _nuevaContrasenaController = TextEditingController();
  final _confirmarContrasenaController = TextEditingController();

  bool _verNuevaContrasena = false;
  bool _cambioExitoso = false;

  @override
  void dispose() {
    _correoController.dispose();
    _codigoController.dispose();
    _nuevaContrasenaController.dispose();
    _confirmarContrasenaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Recuperar acceso',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_cambioExitoso)
                    _vistaExito()
                  else if (vm.codigoEnviado)
                    _pasoDos(vm)
                  else
                    _pasoUno(vm),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _pasoUno(RecuperacionViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.lock_reset_rounded,
          size: 56,
          color: AppTheme.morado,
        ),
        const SizedBox(height: 16),
        const Text(
          '¿Olvidaste tu contraseña?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Ingresa tu correo y te enviaremos un código de 6 dígitos '
          'para que puedas crear una nueva contraseña.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 26),
        TextField(
          controller: _correoController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Correo electrónico',
            prefixIcon: Icon(Icons.email_outlined),
          ),
        ),
        if (vm.error != null) ...[
          const SizedBox(height: 12),
          Text(
            vm.error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red),
          ),
        ],
        const SizedBox(height: 22),
        ElevatedButton(
          onPressed: vm.enviando
              ? null
              : () => vm.solicitarCodigo(_correoController.text),
          child: vm.enviando
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Enviar código'),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Volver a iniciar sesión'),
        ),
      ],
    );
  }

  Widget _pasoDos(RecuperacionViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.mark_email_read_outlined,
          size: 56,
          color: AppTheme.morado,
        ),
        const SizedBox(height: 16),
        const Text(
          'Escribe el código y tu nueva contraseña',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Te enviamos un código a ${vm.correoEnProceso ?? "tu correo"}. '
          'Revisa también la carpeta de spam.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 22),
        TextField(
          controller: _codigoController,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, letterSpacing: 6),
          decoration: const InputDecoration(
            labelText: 'Código de 6 dígitos',
            prefixIcon: Icon(Icons.pin_outlined),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _nuevaContrasenaController,
          obscureText: !_verNuevaContrasena,
          decoration: InputDecoration(
            labelText: 'Nueva contraseña',
            prefixIcon: const Icon(Icons.lock_outlined),
            suffixIcon: IconButton(
              icon: Icon(
                _verNuevaContrasena
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
              onPressed: () {
                setState(() => _verNuevaContrasena = !_verNuevaContrasena);
              },
            ),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _confirmarContrasenaController,
          obscureText: !_verNuevaContrasena,
          decoration: const InputDecoration(
            labelText: 'Confirma la nueva contraseña',
            prefixIcon: Icon(Icons.lock_outlined),
          ),
        ),
        if (vm.error != null) ...[
          const SizedBox(height: 12),
          Text(
            vm.error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red),
          ),
        ],
        const SizedBox(height: 22),
        ElevatedButton(
          onPressed: vm.enviando
              ? null
              : () async {
                  final exito = await vm.confirmarCodigoYCambiarContrasena(
                    codigo: _codigoController.text,
                    nuevaContrasena: _nuevaContrasenaController.text,
                    confirmarContrasena:
                        _confirmarContrasenaController.text,
                  );
                  if (exito && mounted) {
                    setState(() => _cambioExitoso = true);
                  }
                },
          child: vm.enviando
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Cambiar contraseña'),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: vm.enviando
              ? null
              : () {
                  _codigoController.clear();
                  vm.reiniciar();
                },
          child: const Text('No me llegó el código / usar otro correo'),
        ),
      ],
    );
  }

  Widget _vistaExito() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 40),
        const Icon(
          Icons.check_circle_outline,
          size: 64,
          color: Colors.green,
        ),
        const SizedBox(height: 16),
        const Text(
          '¡Contraseña actualizada!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Ya puedes iniciar sesión con tu nueva contraseña.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 26),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Ir a iniciar sesión'),
        ),
      ],
    );
  }
}
