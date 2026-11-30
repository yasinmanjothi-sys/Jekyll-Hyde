# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
npm run dev            # Next.js dev server (localhost:3000)
npm run build           # static export build -> out/
npm run start           # serve the production build with `next start`
npm run start:custom     # serve via server.js (custom Node server, middleware-style routing)
npm run lint            # eslint
node scripts/generate-archive.js   # regenerate src/lib/posters-data.ts from public/archive/
./deploy.sh              # build + zip only files changed since the last deploy (./deploy.sh --save after confirming upload)
```

No env files or external credentials are used anywhere in this project.

See `SETUP.md` for the full onboarding, poster-upload, and deploy walkthrough — this file
focuses on architecture.

## Architecture

Next.js App Router site for Jekyll & Hyde, a cocktail bar in Nairobi. Statically exported
(`next.config.ts` sets `output: "export"`, `images.unoptimized: true`, `trailingSlash: true`)
because it's hosted on 20i shared hosting, not Vercel — there is no server runtime in
production, so anything requiring API routes or SSR won't work as deployed. Deployment is a
manual zip-upload via `deploy.sh` (see below), decoupled from git entirely.

### Poster/archive system

`public/archive/<day>/` (`tuesday`, `wednesday`, `thursday`, `friday`, `saturday`,
`closing-rituals`, `collaboration-events`) holds event poster images/videos, named
`N_TIME.ext` (e.g. `12_9pm.PNG`). `scripts/generate-archive.js` reads these folders and
regenerates `src/lib/posters-data.ts` — **that file is auto-generated and must never be
hand-edited**; always add images to `public/archive/` and re-run the script instead.

Two things consume `posters-data.ts`:
- `src/app/archive/[eventSlug]/ArchiveClient.tsx` — the full per-day archive gallery.
- `src/components/WeeklyEvents.tsx` — pulls the **highest-numbered** poster in each day's
  folder as "this week's" poster for the homepage; falls back to a static `/events/<day>.jpg`
  image if a day's archive folder is empty.

`src/app/archive/[eventSlug]/page.tsx`'s `generateStaticParams` currently lists six days and
omits `collaboration-events` — so even though that folder exists and has a valid `EventSlug`
type entry, there's no static route generated for it. Worth fixing if that day's archive page
needs to be reachable.

`src/lib/dj-sets-data.ts` (DJ sets shown via `AudioAlchemy.tsx`) is maintained by hand, unlike
the posters data — add new sets there directly with a YouTube video ID.

### Layout composition

`src/app/layout.tsx` renders both `NavigationBar` and `SiteHeader` unconditionally above
`{children}` on every route — they're two distinct, simultaneously-rendered header
components, not alternatives. Page sections are composed directly in `src/app/page.tsx`
(`Hero`, `WeeklyEvents`, `AudioAlchemy`, `SocialGallery`, `Menu`, `WeekdaySpecials`,
`AwardsRecognition`, `Location`, `Footer`).

`src/components/Menu.backup.tsx` is a dead, unreferenced copy of `Menu.tsx`, and
`src/components/FeaturedSpecialEvent.tsx` is a dead, unreferenced promo component (hardcodes
a path to a since-deleted archive poster) — neither is imported anywhere.

`WeeklyEvents.tsx` shows a plain "Poster coming soon" text placeholder for any day with no
archive poster (`hasPoster` check), instead of pointing at the long-dead `public/events/*.jpg`
fallback images (those were deleted from the repo in Feb 2026; the fallback reference in code
was never cleaned up, and only became visible once `public/archive/` was wiped).

`src/middleware.ts` uses the deprecated Next.js middleware convention (Next 16 warns to
migrate to `proxy.ts`); it currently only inspects the user agent and doesn't yet branch
behavior on it.

### Deploy workflow

`deploy.sh` builds via `next build`, then diffs `out/` against a local snapshot
(`.deploy-snapshot/`, gitignored) to produce a delta zip of only changed files for upload to
the host's `public_html`. First run (no snapshot yet) produces a full zip instead. Run
`./deploy.sh --save` after confirming a successful upload to refresh the snapshot baseline.
`.htaccess.maintenance_on` can be swapped in as `.htaccess` on the server to redirect to
`public/maintenance.html` during a deploy.
