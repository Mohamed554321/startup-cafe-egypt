-- Startup Café Egypt - PostgreSQL / Supabase Schema

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  governorate text not null default 'القاهرة',
  interests text[] default '{}',
  coffee_status text default 'متواجد في الكافيه',
  is_open_to_work boolean default false,
  startup_info jsonb default '{}'::jsonb,
  portfolio_items jsonb default '[]'::jsonb,
  created_at timestamptz default now()
);

create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid references public.profiles(id) on delete cascade,
  category text not null check (category in ('problem_solution', 'opportunity', 'experience', 'discussion')),
  governorate text,
  content text not null,
  image_url text,
  ai_tags text[] default '{}',
  created_at timestamptz default now()
);

create table if not exists public.ecosystem_directory (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  entity_type text not null,
  funding_stage text,
  sectors text[] default '{}',
  governorates text[] default '{}',
  apply_url text not null
);

create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  participant_a uuid references public.profiles(id) on delete cascade,
  participant_b uuid references public.profiles(id) on delete cascade,
  created_at timestamptz default now()
);

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid references public.conversations(id) on delete cascade,
  sender_id uuid references public.profiles(id) on delete cascade,
  body text not null,
  is_read boolean default false,
  created_at timestamptz default now()
);
