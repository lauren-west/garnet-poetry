-- Garnet Girls Poetry Club: Blind Guess.
-- Run once in Supabase → SQL Editor → New query → Run (after season2.sql).
--
-- For 48 hours after each Season 2 deadline the poems show without names, and everyone guesses
-- who wrote which. make_guess() only accepts guesses inside that window, by the database clock.
-- Every guess is kept; the latest one per guesser per poem counts.
-- (No apostrophes in these comments, and each function uses its own $tag$ quoting,
-- because the Supabase SQL Editor can misread those.)

-- Prompt 12 (thanks for everything) is due at 6 PM Pacific on Dec 13 instead of 11:59 PM.
create or replace function public.prompt_due(p smallint) returns timestamptz
language sql immutable as $due$
  select case when p = 12 then timestamp '2026-12-13 18:00' at time zone 'America/Los_Angeles'
              else (case when p <= 8 then date '2026-11-15' + 2 * p
                         else date '2026-12-01' + 3 * (p - 8) end
                    + time '23:59:59.999') at time zone 'America/Los_Angeles' end
$due$;

create table if not exists public.guesses (
  id            bigint generated always as identity primary key,
  submission_id bigint not null references public.submissions(id) on delete cascade,
  guesser       smallint not null check (guesser between 0 and 3),   -- 0 Hattie, 1 Marina, 2 Avery, 3 Lauren
  guess         smallint not null check (guess between 0 and 3),
  created_at    timestamptz not null default now()
);

-- Anyone can read guesses (for the scoreboard). Adding one only goes through make_guess().
alter table public.guesses enable row level security;
drop policy if exists "read guesses" on public.guesses;
create policy "read guesses" on public.guesses for select to anon, authenticated using (true);

create or replace function public.make_guess(p_submission bigint, p_guesser smallint, p_guess smallint)
returns public.guesses language plpgsql security definer set search_path = public as $guess$
declare s public.submissions; g public.guesses;
begin
  select * into s from public.submissions where id = p_submission;
  if s.id is null then raise exception 'That poem is gone.'; end if;
  if s.prompt < 9 then raise exception 'Blind Guess starts with Season 2.'; end if;
  if now() <= public.prompt_due(s.prompt) then raise exception 'Guessing opens at the deadline.'; end if;
  if now() > public.prompt_due(s.prompt) + interval '48 hours' then raise exception 'Guessing is closed: the names are out.'; end if;
  insert into public.guesses (submission_id, guesser, guess) values (p_submission, p_guesser, p_guess) returning * into g;
  return g;
end $guess$;

revoke all on function public.make_guess(bigint, smallint, smallint) from public;
grant execute on function public.make_guess(bigint, smallint, smallint) to anon, authenticated;
