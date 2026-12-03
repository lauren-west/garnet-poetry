-- Garnet Girls Poetry Club, Season 2: four more prompts (9 to 12), a new one every three days.
-- Run once in Supabase → SQL Editor → New query → Run (after schema.sql, editing.sql and deleting.sql).
-- (No apostrophes in these comments, and the function uses its own $tag$ quoting,
-- because the Supabase SQL Editor can misread those.)

-- Allow prompt numbers up to 12.
alter table public.submissions drop constraint if exists submissions_prompt_check;
alter table public.submissions add constraint submissions_prompt_check check (prompt between 1 and 12);

-- Deadlines: Season 1 (prompts 1 to 8) at 11:59 PM Pacific on Nov 17, 19, 21, 23, 25, 27, 29 and Dec 1.
-- Season 2 (prompts 9 to 12) at 11:59 PM Pacific on Dec 4, 7, 10 and 13.
create or replace function public.prompt_due(p smallint) returns timestamptz
language sql immutable as $due$
  select (case when p <= 8 then date '2026-11-15' + 2 * p
               else date '2026-12-01' + 3 * (p - 8) end
          + time '23:59:59.999') at time zone 'America/Los_Angeles'
$due$;
