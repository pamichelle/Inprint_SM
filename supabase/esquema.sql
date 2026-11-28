-- ============================================================================
-- InPrint — esquema de base de datos para Supabase (Postgres)
-- ============================================================================
-- Cómo usarlo:
--   1. Crea un proyecto en https://supabase.com
--   2. Ve a "SQL Editor" → "New query"
--   3. Pega TODO este archivo y dale "Run".
--   4. Repite si agregas algo nuevo después (es seguro volver a correrlo,
--      usa "if not exists" / "or replace" donde se puede).
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 1. PERFILES (datos de cada usuario; la autenticación real vive en
--    auth.users, que ya trae Supabase, y aquí solo guardamos lo extra:
--    nombre, teléfono, rol, activo/inactivo).
-- ---------------------------------------------------------------------------
create table if not exists public.perfiles (
  id uuid primary key references auth.users (id) on delete cascade,
  nombre text not null default '',
  apellidos text not null default '',
  correo text not null unique,
  telefono text not null default '',
  rol text not null default 'cliente'
    check (rol in ('cliente', 'operador', 'administrador')),
  activo boolean not null default true,
  fecha_registro timestamptz not null default now()
);

-- Función auxiliar: ¿el usuario que hace la petición es administrador?
-- "security definer" permite que la función lea la tabla perfiles saltándose
-- las políticas de RLS (si no, se generaría una referencia circular).
create or replace function public.es_administrador()
returns boolean
language sql
security definer
stable
as $$
  select exists (
    select 1 from public.perfiles
    where id = auth.uid() and rol = 'administrador'
  );
$$;

create or replace function public.es_operador_o_admin()
returns boolean
language sql
security definer
stable
as $$
  select exists (
    select 1 from public.perfiles
    where id = auth.uid() and rol in ('operador', 'administrador')
  );
$$;

-- Correo del usuario que hace la petición (para comparar contra
-- correo_cliente / correo_destinatario en pedidos y notificaciones).
create or replace function public.mi_correo()
returns text
language sql
security definer
stable
as $$
  select correo from public.perfiles where id = auth.uid();
$$;

-- Trigger: cuando alguien se registra (auth.users), se crea su fila en
-- "perfiles" SIEMPRE con rol 'cliente', sin importar qué mande el cliente
-- de la app. Así, aunque alguien manipule la app o llame a la API
-- directamente, es imposible autoasignarse operador/administrador.
create or replace function public.manejar_nuevo_usuario()
returns trigger
language plpgsql
security definer
as $$
begin
  insert into public.perfiles (id, nombre, apellidos, correo, telefono, rol)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'nombre', ''),
    coalesce(new.raw_user_meta_data ->> 'apellidos', ''),
    new.email,
    coalesce(new.raw_user_meta_data ->> 'telefono', ''),
    'cliente'
  );
  return new;
end;
$$;

drop trigger if exists al_crear_usuario on auth.users;
create trigger al_crear_usuario
  after insert on auth.users
  for each row execute function public.manejar_nuevo_usuario();

-- Trigger: aunque alguien logre mandar un UPDATE directo a su propia fila
-- de perfiles cambiando "rol" o "activo", se revierte automáticamente a
-- menos que quien hace el cambio sea administrador.
create or replace function public.proteger_cambios_sensibles()
returns trigger
language plpgsql
security definer
as $$
begin
  if not public.es_administrador() then
    new.rol := old.rol;
    new.activo := old.activo;
  end if;
  return new;
end;
$$;

drop trigger if exists proteger_perfiles on public.perfiles;
create trigger proteger_perfiles
  before update on public.perfiles
  for each row execute function public.proteger_cambios_sensibles();

alter table public.perfiles enable row level security;

drop policy if exists "ver_perfiles" on public.perfiles;
create policy "ver_perfiles" on public.perfiles
  for select
  using (auth.uid() = id or public.es_operador_o_admin());

drop policy if exists "editar_mi_perfil" on public.perfiles;
create policy "editar_mi_perfil" on public.perfiles
  for update
  using (auth.uid() = id or public.es_administrador())
  with check (auth.uid() = id or public.es_administrador());

-- Solo un administrador puede dar de alta usuarios manualmente desde la
-- app (los clientes se dan de alta solos vía el registro normal, que pasa
-- por auth.users + el trigger de arriba, no por aquí).
drop policy if exists "admin_crea_perfiles" on public.perfiles;
create policy "admin_crea_perfiles" on public.perfiles
  for insert
  with check (public.es_administrador());

-- ---------------------------------------------------------------------------
-- 2. ROLES (catálogo descriptivo; los 3 roles son fijos, solo se edita
--    su descripción).
-- ---------------------------------------------------------------------------
create table if not exists public.roles (
  id bigint generated always as identity primary key,
  nombre text not null unique,
  descripcion text not null default '',
  fijo boolean not null default true
);

insert into public.roles (nombre, descripcion, fijo)
values
  ('cliente', 'Puede crear y dar seguimiento a sus propios pedidos.', true),
  ('operador', 'Atiende pedidos, cotizaciones y servicios.', true),
  ('administrador', 'Control total: usuarios, roles, servicios y pedidos.', true)
on conflict (nombre) do nothing;

alter table public.roles enable row level security;

drop policy if exists "ver_roles" on public.roles;
create policy "ver_roles" on public.roles
  for select using (auth.role() = 'authenticated');

drop policy if exists "admin_edita_roles" on public.roles;
create policy "admin_edita_roles" on public.roles
  for update using (public.es_administrador())
  with check (public.es_administrador());

-- Nota: a propósito NO se crea política de "delete" para roles: así,
-- aunque alguien lo intente desde la API, la base de datos no deja
-- borrar ninguno de los 3 roles fijos.

-- ---------------------------------------------------------------------------
-- 3. SERVICIOS
-- ---------------------------------------------------------------------------
create table if not exists public.servicios (
  id bigint generated always as identity primary key,
  nombre text not null,
  descripcion text not null default '',
  unidad text not null default '',
  activo boolean not null default true
);

insert into public.servicios (nombre, descripcion, unidad)
select * from (values
  ('Lonas', 'Impresión de lonas publicitarias.', 'm²'),
  ('Tarjetas', 'Tarjetas de presentación.', 'millar'),
  ('Invitaciones', 'Invitaciones personalizadas.', 'pieza'),
  ('Flyers', 'Volantes publicitarios.', 'pieza'),
  ('Etiquetas', 'Etiquetas adhesivas.', 'pieza'),
  ('Copias e impresiones', 'Copias e impresiones en general.', 'hoja')
) as datos(nombre, descripcion, unidad)
where not exists (select 1 from public.servicios);

alter table public.servicios enable row level security;

drop policy if exists "ver_servicios" on public.servicios;
create policy "ver_servicios" on public.servicios
  for select using (auth.role() = 'authenticated');

drop policy if exists "admin_gestiona_servicios" on public.servicios;
create policy "admin_gestiona_servicios" on public.servicios
  for all using (public.es_operador_o_admin())
  with check (public.es_operador_o_admin());

-- ---------------------------------------------------------------------------
-- 4. PEDIDOS (detalles y archivos van como JSON dentro del mismo renglón:
--    simplifica la app y es más que suficiente para este proyecto).
-- ---------------------------------------------------------------------------
create table if not exists public.pedidos (
  id bigint generated always as identity primary key,
  numero text not null unique,
  nombre_cliente text not null,
  correo_cliente text not null,
  servicio text not null default '',
  descripcion text not null default '',
  comentarios text not null default '',
  fecha timestamptz not null default now(),
  fecha_entrega_deseada timestamptz,
  estado text not null default 'pendiente'
    check (estado in ('pendiente', 'enProceso', 'terminado', 'entregado', 'cancelado')),
  detalles jsonb not null default '[]'::jsonb,
  archivos jsonb not null default '[]'::jsonb,
  total_aprobado numeric
);

alter table public.pedidos enable row level security;

drop policy if exists "ver_pedidos" on public.pedidos;
create policy "ver_pedidos" on public.pedidos
  for select
  using (
    correo_cliente = public.mi_correo()
    or public.es_operador_o_admin()
  );

drop policy if exists "cliente_crea_pedido" on public.pedidos;
create policy "cliente_crea_pedido" on public.pedidos
  for insert
  with check (correo_cliente = public.mi_correo());

drop policy if exists "actualizar_pedidos" on public.pedidos;
create policy "actualizar_pedidos" on public.pedidos
  for update
  using (correo_cliente = public.mi_correo() or public.es_operador_o_admin())
  with check (correo_cliente = public.mi_correo() or public.es_operador_o_admin());

-- Numeración automática tipo "0001", "0002"...
create sequence if not exists public.pedidos_numero_seq;

create or replace function public.asignar_numero_pedido()
returns trigger
language plpgsql
as $$
begin
  if new.numero is null or new.numero = '' then
    new.numero := lpad(nextval('public.pedidos_numero_seq')::text, 4, '0');
  end if;
  return new;
end;
$$;

drop trigger if exists antes_de_insertar_pedido on public.pedidos;
create trigger antes_de_insertar_pedido
  before insert on public.pedidos
  for each row execute function public.asignar_numero_pedido();

-- ---------------------------------------------------------------------------
-- 5. COTIZACIONES
-- ---------------------------------------------------------------------------
create table if not exists public.cotizaciones (
  id bigint generated always as identity primary key,
  pedido_id bigint not null references public.pedidos (id) on delete cascade,
  fecha timestamptz not null default now(),
  precio_estimado numeric not null,
  observaciones text not null default '',
  estado text not null default 'pendiente'
    check (estado in ('pendiente', 'aceptada', 'rechazada')),
  version int not null default 1
);

alter table public.cotizaciones enable row level security;

drop policy if exists "ver_cotizaciones" on public.cotizaciones;
create policy "ver_cotizaciones" on public.cotizaciones
  for select
  using (
    public.es_operador_o_admin()
    or exists (
      select 1 from public.pedidos p
      where p.id = pedido_id and p.correo_cliente = public.mi_correo()
    )
  );

drop policy if exists "operador_crea_cotizacion" on public.cotizaciones;
create policy "operador_crea_cotizacion" on public.cotizaciones
  for insert with check (public.es_operador_o_admin());

drop policy if exists "actualizar_cotizacion" on public.cotizaciones;
create policy "actualizar_cotizacion" on public.cotizaciones
  for update
  using (
    public.es_operador_o_admin()
    or exists (
      select 1 from public.pedidos p
      where p.id = pedido_id and p.correo_cliente = public.mi_correo()
    )
  )
  with check (true);

-- ---------------------------------------------------------------------------
-- 6. NOTIFICACIONES
-- ---------------------------------------------------------------------------
create table if not exists public.notificaciones (
  id bigint generated always as identity primary key,
  correo_destinatario text not null,
  titulo text not null,
  mensaje text not null,
  fecha timestamptz not null default now(),
  leida boolean not null default false,
  pedido_id bigint references public.pedidos (id) on delete set null
);

alter table public.notificaciones enable row level security;

drop policy if exists "ver_notificaciones" on public.notificaciones;
create policy "ver_notificaciones" on public.notificaciones
  for select
  using (
    correo_destinatario = public.mi_correo()
    or public.es_operador_o_admin()
  );

drop policy if exists "crear_notificaciones" on public.notificaciones;
create policy "crear_notificaciones" on public.notificaciones
  for insert with check (auth.role() = 'authenticated');

drop policy if exists "marcar_leida" on public.notificaciones;
create policy "marcar_leida" on public.notificaciones
  for update
  using (correo_destinatario = public.mi_correo())
  with check (correo_destinatario = public.mi_correo());

-- ---------------------------------------------------------------------------
-- 7. NOMBRE VISIBLE DE LOS ROLES (editable desde la app; "nombre" sigue
--    siendo la clave fija interna con la que funciona todo el sistema).
-- ---------------------------------------------------------------------------
alter table public.roles add column if not exists nombre_visible text;

update public.roles
set nombre_visible = initcap(nombre)
where nombre_visible is null;

alter table public.roles alter column nombre_visible set not null;

-- ---------------------------------------------------------------------------
-- 8. Notificar a administración saltándose RLS (un cliente normal no
--    puede leer los correos de otras cuentas, así que sin esta función
--    "security definer" nunca se enteraban de los pedidos nuevos).
-- ---------------------------------------------------------------------------
create or replace function public.notificar_administracion(
  p_titulo text,
  p_mensaje text,
  p_pedido_id bigint default null
)
returns void
language plpgsql
security definer
as $$
begin
  insert into public.notificaciones (correo_destinatario, titulo, mensaje, pedido_id)
  select correo, p_titulo, p_mensaje, p_pedido_id
  from public.perfiles
  where rol in ('administrador', 'operador');
end;
$$;

grant execute on function public.notificar_administracion(text, text, bigint) to authenticated;

-- ============================================================================
-- Fin. Después de correr esto, en "Project Settings → API" copia:
--   - Project URL
--   - anon public key
-- y pégalos en lib/core/config/supabase_config.dart
-- ============================================================================
