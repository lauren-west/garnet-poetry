# Garnet Girls Poetry Club

A poetry challenge site for four poets. Season 1 (Nov 15 – Dec 1): eight prompts, each poem due 48 hours after its prompt drops. Season 2 (Dec 2 – Dec 13): four prompts, one from each poet, each due 72 hours after it drops.

- `index.html` is the whole site (calendar, a bit of inspiration from a random poem, submissions, roasts, Blind Guess).
- `config.js` holds the Supabase URL and anon key.
- `supabase/schema.sql` sets up the poem table and file storage.

## Setup

1. Create a free project at [supabase.com](https://supabase.com).
2. In the project, open **SQL Editor**, paste `supabase/schema.sql`, and run it. Then do the same with `supabase/editing.sql`, `supabase/season2.sql` and `supabase/guessing.sql`.
3. In **Project Settings → API**, copy the Project URL and the `anon` public key into `config.js`.
4. Push to `main`. GitHub Pages serves the site from the repo root.

## Notes

- Submission times come from the database clock, so they can't be faked.
- The site has no logins: anyone with the link can read the poems and submit one.
- To change a poem, just submit it again, any time, even after the deadline. Every version is kept; the newest one per poet per prompt is the final draft (shown first, and the only one counted in the word cloud, awards and zine). The first submission time still decides on time vs late.
- Poems can't be deleted from the site. To remove one (say, sent to the wrong prompt), delete its row in Supabase → Table Editor.
- Blind Guess: for 48 hours after each Season 2 deadline, poems show without names (no times, file names or earlier versions either) and everyone guesses who wrote which. The database only accepts guesses inside that window; the latest guess per person per poem counts. It is an honor system: the names are still in the data for anyone who goes digging.
