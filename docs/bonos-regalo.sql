begin;
create table public.lcm_gift_vouchers (
 id uuid primary key default gen_random_uuid(),
 code bigint generated always as identity unique,
 buyer text not null check (char_length(trim(buyer)) between 1 and 160),
 recipient text not null check (char_length(trim(recipient)) between 1 and 160),
 kind text not null check (kind in ('service','amount')),
 service text,
 face_value numeric(10,2) not null check (face_value > 0),
 paid_amount numeric(10,2) not null check (paid_amount >= 0),
 paid_at timestamptz,
 expires_on date not null,
 redeemed_at timestamptz,
 created_at timestamptz not null default now(),
 created_by uuid not null default auth.uid() references auth.users(id),
 check ((kind='service' and char_length(trim(service)) between 1 and 160 and service is not null) or (kind='amount' and service is null)),
 check (redeemed_at is null or paid_at is not null)
);
alter table public.lcm_gift_vouchers enable row level security;
revoke all on public.lcm_gift_vouchers from public, anon, authenticated;
grant select,insert on public.lcm_gift_vouchers to authenticated;
grant update (paid_at,expires_on,redeemed_at) on public.lcm_gift_vouchers to authenticated;
create policy gift_read on public.lcm_gift_vouchers for select to authenticated using ((select public.is_lcm_admin()));
create policy gift_insert on public.lcm_gift_vouchers for insert to authenticated with check ((select public.is_lcm_admin()) and created_by=(select auth.uid()) and redeemed_at is null);
create policy gift_update on public.lcm_gift_vouchers for update to authenticated using ((select public.is_lcm_admin()) and redeemed_at is null) with check ((select public.is_lcm_admin()));
commit;
