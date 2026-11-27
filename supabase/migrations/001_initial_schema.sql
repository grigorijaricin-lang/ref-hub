-- REF HUB PostgreSQL schema draft
-- Development/test only. Do not insert real participant personal data until hosting
-- region and Russian personal-data compliance have been verified.

create extension if not exists pgcrypto;

create table if not exists public.participants (
  id uuid primary key default gen_random_uuid(),
  public_id char(6) not null unique
    check (public_id ~ '^[0-9]{6}$'),
  telegram_username text not null,
  consent_version text,
  consent_at timestamptz,
  consent_source text,
  status text not null default 'new'
    check (status in ('new', 'active', 'blocked')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists participants_telegram_username_lower_uq
  on public.participants (lower(telegram_username));

create table if not exists public.offers (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  partner_name text not null,
  title text not null,
  description text not null default '',
  participant_reward_rub integer
    check (participant_reward_rub is null or participant_reward_rub >= 0),
  partner_referral_url text,
  is_published boolean not null default false,
  terms_reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.click_events (
  id uuid primary key default gen_random_uuid(),
  participant_id uuid not null references public.participants(id) on delete restrict,
  offer_id uuid not null references public.offers(id) on delete restrict,
  event_type text not null
    check (event_type in ('task_opened', 'redirect_requested')),
  occurred_at timestamptz not null default now()
);

create index if not exists click_events_participant_time_idx
  on public.click_events (participant_id, occurred_at desc);
create index if not exists click_events_offer_time_idx
  on public.click_events (offer_id, occurred_at desc);

alter table public.participants enable row level security;
alter table public.offers enable row level security;
alter table public.click_events enable row level security;

-- Public read access is limited to published offer cards.
drop policy if exists "public can read published offers" on public.offers;
create policy "public can read published offers"
  on public.offers for select
  to anon, authenticated
  using (is_published = true);

-- Intentionally no public insert/update/delete policies for participants or click_events.
-- Registration, click logging, and admin changes must be implemented server-side.
