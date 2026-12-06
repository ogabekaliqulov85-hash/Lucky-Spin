-- Lucky Spin: alohida jadvallar, mavjud users/prizes/spins jadvallariga tegmaydi.
create table if not exists public.ls_users (
  telegram_id text primary key,
  username text,
  balance integer not null default 0 check (balance >= 0),
  created_at timestamptz not null default now()
);
create table if not exists public.ls_prizes (
  id bigserial primary key,
  name text not null,
  points integer not null default 0 check (points >= 0),
  weight integer not null default 1 check (weight > 0),
  active boolean not null default true
);
create table if not exists public.ls_spins (
  id bigserial primary key,
  telegram_id text not null references public.ls_users(telegram_id),
  prize_id bigint not null references public.ls_prizes(id),
  spin_day date not null default (timezone('utc', now())::date),
  created_at timestamptz not null default now(),
  unique(telegram_id, spin_day)
);
alter table public.ls_users enable row level security;
alter table public.ls_prizes enable row level security;
alter table public.ls_spins enable row level security;
revoke all on public.ls_users, public.ls_prizes, public.ls_spins from anon, authenticated;
grant all on public.ls_users, public.ls_prizes, public.ls_spins to service_role;
insert into public.ls_prizes(name,points,weight) values
('5 ball',5,50),('10 ball',10,30),('25 ball',25,15),('50 ball',50,5)
on conflict do nothing;

create or replace function public.ls_spin_once(p_telegram_id text, p_username text default null)
returns table(prize_name text, points integer, balance integer)
language plpgsql security definer set search_path=public as $$
declare
  v_prize public.ls_prizes%rowtype;
  v_user public.ls_users%rowtype;
  v_total integer;
  v_pick integer;
begin
  perform pg_advisory_xact_lock(hashtext(p_telegram_id));
  insert into public.ls_users(telegram_id,username)
  values(p_telegram_id,p_username)
  on conflict(telegram_id) do update set username=excluded.username;
  select * into v_user from public.ls_users where telegram_id=p_telegram_id for update;
  if exists(select 1 from public.ls_spins where telegram_id=p_telegram_id and spin_day=timezone('utc',now())::date) then
    raise exception 'Bugungi bepul aylantirish ishlatildi. Ertaga qayta urinib ko''ring.';
  end if;
  select coalesce(sum(weight),0) into v_total from public.ls_prizes where active;
  if v_total <= 0 then raise exception 'Sovrinlar sozlanmagan'; end if;
  v_pick := floor(random()*v_total)::integer + 1;
  select * into v_prize from (
    select p.*, sum(p.weight) over(order by p.id) as cumulative
    from public.ls_prizes p where p.active
  ) q where cumulative >= v_pick order by id limit 1;
  insert into public.ls_spins(telegram_id,prize_id) values(p_telegram_id,v_prize.id);
  update public.ls_users set balance=balance+v_prize.points where telegram_id=p_telegram_id returning * into v_user;
  return query select v_prize.name,v_prize.points,v_user.balance;
end; $$;
revoke all on function public.ls_spin_once(text,text) from public;
grant execute on function public.ls_spin_once(text,text) to service_role;
