# InPrint

Aplicación móvil para la gestión de pedidos de una imprenta, desarrollada en Flutter con Supabase como backend (base de datos, autenticación y almacenamiento de archivos en tiempo real).

## Propósito

InPrint busca digitalizar y ordenar el flujo de trabajo de una imprenta pequeña o mediana: que los clientes puedan levantar sus propios pedidos desde el celular, que el equipo de administración los cotice y les dé seguimiento, y que todas las partes se mantengan informadas del estado de cada pedido sin depender de mensajes de WhatsApp o llamadas telefónicas.

## Funciones

- **Autenticación de usuarios**: registro con confirmación de correo electrónico, inicio de sesión y recuperación de contraseña mediante un código de verificación (en lugar de un enlace), pensado para funcionar bien desde un APK instalado.
- **Roles de usuario**: Cliente, Operador y Administrador, cada uno con su propia navegación y permisos. Los nombres de los roles son personalizables desde la app (solo su clave interna es fija).
- **Gestión de pedidos**: los clientes crean pedidos especificando servicio, cantidad, tamaño, material, acabado y comentarios; pueden adjuntar archivos (hasta 10 MB) que el equipo de administración puede descargar.
- **Cotizaciones**: el equipo de administración genera cotizaciones por pedido; el cliente puede aceptarlas o rechazarlas.
- **Catálogo de servicios**: administración de los servicios que ofrece la imprenta (lonas, tarjetas, folletos, etc.).
- **Gestión de usuarios y roles**: un administrador puede activar/desactivar cuentas, cambiar roles (con confirmación antes de otorgar un cargo administrativo) y editar el nombre visible de cada rol.
- **Perfil de usuario**: edición de datos personales y cambio de contraseña sin necesidad de cerrar sesión.
- **Notificaciones en tiempo real**: tanto clientes como administradores/operadores reciben notificaciones dentro de la app (campanita) y en la bandeja de notificaciones del celular cuando hay un pedido nuevo, un cambio de estado o una respuesta a una cotización.
- **Actualización en vivo**: los cambios de estado de pedidos y cotizaciones se reflejan al instante en la pantalla, sin necesidad de recargar.

## Requisitos

- Flutter SDK (versión estable reciente).
- Una cuenta y un proyecto en Supabase (plan gratuito es suficiente).
- Android Studio o VS Code con la extensión de Flutter/Dart.
- Un dispositivo Android (físico o emulador) o un navegador, para pruebas.

## Instrucciones de instalación

1. Clona este repositorio:
   ```
   git clone https://github.com/pamichelle/Inprint_SM.git
   cd Inprint_SM
   ```

2. Instala las dependencias de Flutter:
   ```
   flutter pub get
   ```

3. Crea un proyecto en Supabase y, dentro del **SQL Editor**, ejecuta el contenido completo de `supabase/esquema.sql` (crea las tablas, políticas de seguridad y funciones necesarias).

4. En Supabase, ve a **Project Settings → API** y copia tu **Project URL** y tu **anon public key**. Pégalas en `lib/core/config/supabase_config.dart`.

5. Crea un bucket de Storage llamado `archivos-pedidos` (público) desde **Storage → New bucket**, para que funcione la subida de archivos adjuntos.

6. (Opcional, para notificaciones por correo) Configura un proveedor SMTP propio en **Authentication → Settings → SMTP**, para poder personalizar las plantillas de correo (confirmación de cuenta y recuperación de contraseña con código).

7. Ejecuta la app en modo de desarrollo:
   ```
   flutter run
   ```

8. Para generar el instalable de Android:
flutter build apk --release

El archivo queda en `build/app/outputs/flutter-apk/app-release.apk`.

## Uso

1. Al abrir la app por primera vez, regístrate con tu correo, nombre, apellidos, teléfono y contraseña. Debes confirmar tu correo antes de poder iniciar sesión.
2. Toda cuenta nueva se crea automáticamente con el rol **Cliente**.
3. Como cliente, puedes:
- Crear pedidos nuevos, eligiendo servicio, cantidad y especificaciones, y adjuntando archivos si lo necesitas.
- Ver el estado de tus pedidos y responder a las cotizaciones que te envíe el equipo.
- Editar tu perfil y cambiar tu contraseña desde "Mi cuenta".
4. Para probar las funciones de **Operador** o **Administrador**, un administrador existente debe entrar a "Usuarios" y subirle el rol a la cuenta deseada (la base de datos nunca permite que una cuenta se autoasigne estos roles).
5. Como administrador u operador puedes:
- Ver y gestionar todos los pedidos, cambiar su estado y generar cotizaciones.
- Administrar el catálogo de servicios.
- Administrar usuarios (roles, activar/desactivar cuentas).
- Personalizar el nombre visible de los roles desde la pantalla "Roles".

## Tecnologías utilizadas

- **Flutter / Dart** — interfaz y lógica de la app, con arquitectura por capas (dominio, datos, presentación).
- **Supabase** — base de datos PostgreSQL, autenticación, Storage y Realtime.
- **flutter_local_notifications** — notificaciones nativas en Android/iOS.

## Autoras

Paola Michelle González Arredondo y Sofía Martínez Aguilar — Universidad Tecnológica del Norte de Guanajuato (UTNG).

## Carta de Agradecimiento firmada

![parte 1](assets/images/01.jpeg)
![parte 2](assets/images/02.jpeg)
