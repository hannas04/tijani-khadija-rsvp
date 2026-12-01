create table if not exists public.rsvps (
  id uuid primary key default gen_random_uuid(),
  event_slug text not null,
  name text not null,
  phone text not null,
  status text not null check (status in ('attending', 'declining')),
  plus_ones smallint not null default 0 check (plus_ones between 0 and 5),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (event_slug, phone)
);

alter table public.rsvps enable row level security;

create or replace function public.submit_rsvp(
  p_event text,
  p_name text,
  p_phone text,
  p_status text,
  p_plus smallint
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if char_length(trim(p_name)) < 3 then
    raise exception 'Name is required';
  end if;

  if char_length(trim(p_phone)) < 8 then
    raise exception 'Valid phone number is required';
  end if;

  if p_status not in ('attending', 'declining') then
    raise exception 'Invalid RSVP status';
  end if;

  if p_plus < 0 or p_plus > 5 then
    raise exception 'Plus ones must be between 0 and 5';
  end if;

  insert into public.rsvps (
    event_slug,
    name,
    phone,
    status,
    plus_ones
  )
  values (
    p_event,
    trim(p_name),
    trim(p_phone),
    p_status,
    p_plus
  )
  on conflict (event_slug, phone)
  do update set
    name = excluded.name,
    status = excluded.status,
    plus_ones = excluded.plus_ones,
    updated_at = now();
end;
$$;

revoke all on function public.submit_rsvp(text, text, text, text, smallint) from public;
grant execute on function public.submit_rsvp(text, text, text, text, smallint) to anon, authenticated;
