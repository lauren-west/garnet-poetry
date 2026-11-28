-- Garnet Girls Poetry Club: let poets delete their own poems.
-- Run once in Supabase → SQL Editor → New query → Run (after schema.sql and editing.sql).
--
-- delete_poem() only removes a poem when given its secret edit key (the same key editing uses),
-- and only until the deadline for that prompt or for one hour after submitting, whichever is later.
-- The hour covers a poem sent to the wrong prompt after that prompt already closed.
-- (No apostrophes in these comments, and the function uses its own $tag$ quoting,
-- because the Supabase SQL Editor can misread those.)

create or replace function public.delete_poem(p_id bigint, p_key uuid)
returns bigint language plpgsql security definer set search_path = public as $del$
declare r public.submissions;
begin
  if not exists (select 1 from public.submission_keys where submission_id = p_id and edit_key = p_key) then
    raise exception 'You can only delete poems you submitted from this browser.';
  end if;
  select * into r from public.submissions where id = p_id;
  if now() > greatest(public.prompt_due(r.prompt), r.submitted_at + interval '1 hour') then
    raise exception 'This poem is locked now, so it can no longer be deleted.';
  end if;
  delete from public.submissions where id = p_id;   -- its edit key goes with it (on delete cascade)
  return p_id;
end $del$;

revoke all on function public.delete_poem(bigint, uuid) from public;
grant execute on function public.delete_poem(bigint, uuid) to anon, authenticated;
