# Setup on a new machine

This is a Next.js site. Nothing besides this repo is needed — no env files, no secrets.

```bash
git clone https://github.com/yasinmanjothi-sys/Jekyll-Hyde.git
cd Jekyll-Hyde
npm install
npm run dev
```

Open http://localhost:3000. Edit files under `src/` — the dev server hot-reloads.

> If you're editing via a worktree (e.g. `.claude/worktrees/...`), the dev server must be
> started from the **main repo folder**, not the worktree, or changes won't show at
> localhost.

## Adding this week's posters

Event posters live in `public/archive/<day>/`, where `<day>` is one of:
`tuesday`, `wednesday`, `thursday`, `friday`, `saturday`, `closing-rituals`, `collaboration-events`.

1. Drop the new poster image/video into the right day folder.
2. Name it `N_TIME.ext` — e.g. `12_9pm.PNG`. `N` is just a running number (higher = newer);
   `TIME` is shown on the site and is optional.
3. Run:
   ```bash
   node scripts/generate-archive.js
   ```
   This regenerates `src/lib/posters-data.ts` from whatever is in `public/archive/`.
   **Never edit that file by hand** — it's overwritten every time the script runs.
4. The highest-numbered poster in each day folder is what shows as *this week's* poster
   on the homepage; everything else is browsable under that day's archive page.

The archive was wiped clean on 2026-12-01 to save space — it starts fresh from here.

## DJ sets

`src/lib/dj-sets-data.ts` is maintained by hand (not auto-generated) — add new sets there
directly, pulling in a YouTube video ID.

## Deploying

The site is statically exported and uploaded to shared hosting (not Vercel):

```bash
./deploy.sh          # builds, and zips only files changed since the last deploy
# upload + extract the resulting jekyll-hyde-delta.zip into public_html
./deploy.sh --save   # run AFTER confirming the upload worked, to save a new snapshot baseline
```

First deploy ever (no snapshot yet) produces a full zip instead of a delta — same idea.

`server.js` is an alternative custom Node server (`npm run start:custom`) for environments
that need middleware-style routing instead of the default `next start`.

`.htaccess.maintenance_on` can be renamed to `.htaccess` on the server to put up a maintenance
redirect page (`public/maintenance.html`) while deploying.

## Everything else

- `red-boat-badge.js` / `test-badge.html` — a small standalone attribution badge script, unrelated to the Next.js app itself.
- No `.env` files or external credentials are used anywhere in this project.
