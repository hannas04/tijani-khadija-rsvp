-- Run this in the Supabase SQL Editor for project ww...ffka.
-- It sets the aisha-abu RSVP event to stay open through 5 November 2027.

create table if not exists public.events (
  slug text primary key,
  accepting_responses boolean not null default true,
  rsvp_deadline timestamptz
);

insert into public.events (slug, accepting_responses, rsvp_deadline)
values ('aisha-abu', true, '2027-11-05T23:59:59+01:00')
on conflict (slug) do update
set accepting_responses = true,
    rsvp_deadline = '2027-11-05T23:59:59+01:00';