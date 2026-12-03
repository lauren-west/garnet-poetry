# Garnet Girls Poetry Club

A poetry challenge site for four poets. Season 1 (Nov 15 – Dec 1): eight prompts, each poem due 48 hours after its prompt drops. Season 2 (Dec 2 – Dec 13): four prompts, one from each poet, each due 72 hours after it drops.

- `index.html` is the whole site (calendar, a bit of inspiration from a random poem, submissions, roasts, Hall of Shame).
- `config.js` holds the Supabase URL and anon key.
- `supabase/schema.sql` sets up the poem table and file storage.

## Setup

1. Create a free project at [supabase.com](https://supabase.com).
2. In the project, open **SQL Editor**, paste `supabase/schema.sql`, and run it. Then do the same with `supabase/editing.sql`, `supabase/deleting.sql` and `supabase/season2.sql`.
3. In **Project Settings → API**, copy the Project URL and the `anon` public key into `config.js`.
4. Push to `main`. GitHub Pages serves the site from the repo root.

## Notes

- Submission times come from the database clock, so they can't be faked.
- The site has no logins: anyone with the link can read the poems and submit one.
- Poets can edit their own poem until that prompt's deadline. To turn this on, run `supabase/editing.sql` once in the SQL Editor. Submitting gives the poet's browser a secret edit key, and the original submission time still counts. To edit from another browser, open the site with `#claim=<poem id>.<edit key>` on the end of the URL (keys are in the `submission_keys` table).
- Poets can delete their own poem from the browser they submitted it from, until the prompt's deadline or for an hour after submitting, whichever is later (so a poem sent to the wrong prompt can be taken back). To turn this on, run `supabase/deleting.sql` once in the SQL Editor. Anything else can be removed by deleting its row in Supabase → Table Editor.
