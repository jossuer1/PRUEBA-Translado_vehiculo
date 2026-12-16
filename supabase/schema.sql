-- Solo para datos públicos de demostración en un proyecto de Supabase.
begin;

create table if not exists public.ubicaciones (
  id bigint generated always as identity primary key,
  latitud double precision not null,
  longitud double precision not null,
  fecha timestamptz not null default now()
);

create table if not exists public.frenazos (
  id bigint generated always as identity primary key,
  latitud double precision,
  longitud double precision,
  aceleracion double precision not null,
  es_simulado boolean not null,
  es_peligroso boolean not null default false,
  fecha timestamptz not null default now()
);

create table if not exists public.mensajes (
  id bigint generated always as identity primary key,
  remitente text not null check (remitente in ('conductor', 'supervisor', 'sistema')),
  contenido text not null,
  fecha timestamptz not null default now()
);

grant usage on schema public to anon;
revoke all on public.ubicaciones, public.frenazos, public.mensajes from public, anon, authenticated;
grant select, insert on public.ubicaciones, public.frenazos, public.mensajes to anon;

alter table public.ubicaciones enable row level security;
drop policy if exists lectura_demo on public.ubicaciones;
create policy lectura_demo on public.ubicaciones for select to anon using (true);
drop policy if exists insercion_demo on public.ubicaciones;
create policy insercion_demo on public.ubicaciones for insert to anon with check (true);

alter table public.frenazos enable row level security;
drop policy if exists lectura_demo on public.frenazos;
create policy lectura_demo on public.frenazos for select to anon using (true);
drop policy if exists insercion_demo on public.frenazos;
create policy insercion_demo on public.frenazos for insert to anon with check (true);

alter table public.mensajes enable row level security;
drop policy if exists lectura_demo on public.mensajes;
create policy lectura_demo on public.mensajes for select to anon using (true);
drop policy if exists insercion_demo on public.mensajes;
create policy insercion_demo on public.mensajes for insert to anon with check (true);

do $$
declare
  tabla text;
begin
  foreach tabla in array array['ubicaciones', 'frenazos', 'mensajes'] loop
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = tabla
    ) then
      execute format('alter publication supabase_realtime add table public.%I', tabla);
    end if;
  end loop;
end $$;

commit;
