-- AulaEval: esquema mínimo para sincronización de datos por docente
-- Ejecuta este script en Supabase > SQL Editor.
-- La tabla almacena el espacio de trabajo de cada usuario autenticado.
create table if not exists public.teacher_workspaces (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{"evaluations":[],"rubrics":[]}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.teacher_workspaces enable row level security;

drop policy if exists "Teachers can read own workspace" on public.teacher_workspaces;
create policy "Teachers can read own workspace"
on public.teacher_workspaces for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "Teachers can insert own workspace" on public.teacher_workspaces;
create policy "Teachers can insert own workspace"
on public.teacher_workspaces for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists "Teachers can update own workspace" on public.teacher_workspaces;
create policy "Teachers can update own workspace"
on public.teacher_workspaces for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

-- Recomendado: en Authentication > Providers, habilitar Email.
-- Crear el usuario docente desde Supabase Authentication antes de iniciar sesión.
-- Nunca incluir la clave service_role en el navegador.

-- ============================================================
-- Tabla de usuarios de la app (perfil y rol)
-- Las contraseñas NO se guardan aquí: las maneja Supabase Auth
-- (cifradas). Esta tabla guarda el nombre de usuario y el rol.
-- En la app se entra con "usuario"; internamente se usa el correo
-- usuario@profehector.app en Supabase Auth.
-- ============================================================
create table if not exists public.usuarios (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null unique,
  nombre text,
  rol text not null default 'docente' check (rol in ('admin','docente')),
  creado_en timestamptz not null default now()
);

alter table public.usuarios enable row level security;

-- Función auxiliar: ¿el usuario actual es admin? (evita recursión en RLS)
create or replace function public.es_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.usuarios where id = auth.uid() and rol = 'admin');
$$;

drop policy if exists "Usuarios ven su perfil o admin ve todos" on public.usuarios;
create policy "Usuarios ven su perfil o admin ve todos"
on public.usuarios for select to authenticated
using (id = auth.uid() or public.es_admin());

drop policy if exists "Solo admin modifica usuarios" on public.usuarios;
create policy "Solo admin modifica usuarios"
on public.usuarios for all to authenticated
using (public.es_admin()) with check (public.es_admin());

-- Crea automáticamente la fila en usuarios cuando se agrega una cuenta en Auth
create or replace function public.crear_perfil_usuario()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.usuarios (id, username)
  values (new.id, split_part(new.email, '@', 1))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists al_crear_usuario on auth.users;
create trigger al_crear_usuario
after insert on auth.users
for each row execute function public.crear_perfil_usuario();

-- Perfiles para cuentas que ya existían antes de crear la tabla
insert into public.usuarios (id, username)
select id, split_part(email, '@', 1) from auth.users
on conflict (id) do nothing;

-- Usuario administrador: primero crea la cuenta en
-- Authentication > Users > Add user > Create new user
--   Email: profehector@profehector.app   (marca "Auto Confirm User")
-- y luego ejecuta (o vuelve a ejecutar) esta línea:
update public.usuarios set rol = 'admin', nombre = 'Profe Héctor'
where username = 'profehector';
