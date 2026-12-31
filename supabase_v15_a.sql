-- PASO A (antes de publicar la v1.5). No rompe la v1.4. Se puede ejecutar más de una vez.
create table if not exists public.score_matches (
  match_id uuid primary key,
  user_id uuid not null references auth.users on delete cascade,
  created_at timestamptz not null default now());
create index if not exists score_matches_user_time on public.score_matches (user_id, created_at);
alter table public.score_matches enable row level security; -- sin políticas: solo la usa la función
revoke all on public.score_matches from anon, authenticated;

create or replace function public.submit_match(p_match_id uuid, p_name text, p_role text, p_won boolean, p_cup int)
returns void language plpgsql security definer set search_path = '' as $$
declare uid uuid := auth.uid();
begin
  if uid is null then raise exception 'sin sesion' using errcode = 'PT401'; end if;
  if p_match_id is null or p_won is null or p_cup is null or p_cup not between 0 and 5
     or coalesce(char_length(p_name), 0) not between 1 and 14
     or coalesce(p_role, '') not in ('Punta','Opuesto','Central','Armador','Líbero')
  then raise exception 'datos invalidos'; end if;
  perform pg_advisory_xact_lock(hashtext(uid::text));
  if exists (select 1 from public.score_matches where match_id = p_match_id) then return; end if;
  if (select count(*) from public.score_matches where user_id = uid and created_at > now() - interval '1 hour') >= 30
  then raise exception 'demasiados partidos' using errcode = 'PT429'; end if;
  insert into public.score_matches (match_id, user_id) values (p_match_id, uid);
  insert into public.scores as s (user_id, name, role, wins, losses, cup, points)
  values (uid, p_name, p_role, p_won::int, (not p_won)::int,
          case when p_won and p_cup = 1 then 1 else 0 end, case when p_won then 3 else 1 end)
  on conflict (user_id) do update set
    name = excluded.name, role = excluded.role,
    wins = s.wins + excluded.wins, losses = s.losses + excluded.losses,
    points = s.points + excluded.points,
    cup = case when p_won and p_cup = s.cup + 1 then p_cup else s.cup end; -- la copa avanza de a una
end $$;
revoke all on function public.submit_match(uuid, text, text, boolean, int) from public, anon;
grant execute on function public.submit_match(uuid, text, text, boolean, int) to authenticated;

-- Forma del kit. "not valid": no revisa filas viejas, sí las escrituras nuevas
alter table public.kits drop constraint if exists kit_shape;
alter table public.kits add constraint kit_shape check (
  coalesce(jsonb_typeof(kit) = 'object' and pg_column_size(kit) < 200
  and kit->>'c' ~ '^#[0-9a-f]{6}$' and kit->>'d' ~ '^#[0-9a-f]{6}$'
  and jsonb_typeof(kit->'n') = 'number', false)) not valid;
