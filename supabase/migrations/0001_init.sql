-- Prezzy schema.
--
-- Secrecy model: clients NEVER read these tables directly. RLS is enabled with
-- no permissive policies, so the `anon`/`authenticated` roles get nothing. Only
-- the Edge Functions (running with the service-role key, which bypasses RLS)
-- read and write. The `reveal` function returns exactly one row by token; there
-- is deliberately no endpoint that lists a whole group's assignments.

create extension if not exists "pgcrypto";

create table if not exists public.groups (
    id            uuid primary key default gen_random_uuid(),
    organiser_id  uuid not null,                 -- opaque per-install id, for grouping only
    name          text not null,
    budget        numeric,
    currency      text not null default 'AUD',
    exchange_date date,
    created_at    timestamptz not null default now()
);

create table if not exists public.reveals (
    token           text primary key,            -- unguessable; generated server-side
    group_id        uuid not null references public.groups(id) on delete cascade,
    recipient_name  text not null,               -- the person opening the link
    giftee_name     text not null,               -- who they drew
    giftee_wishlist jsonb not null default '[]'::jsonb,
    budget          numeric,
    currency        text not null default 'AUD',
    viewed_at       timestamptz
);

create index if not exists reveals_group_id_idx on public.reveals(group_id);
create index if not exists groups_organiser_idx on public.groups(organiser_id);

-- Lock everything down. RLS on + zero policies = no direct client access.
alter table public.groups  enable row level security;
alter table public.reveals enable row level security;
