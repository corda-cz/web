# ČLK Corda – new website: implementation plan

Status: **live at https://corda.skauting.cz/** since 2026-12-07 (repo corda-cz/web) · Last updated: 2026-12-07 (this plan is historical; `AGENTS.md` is current)

For how the code works and current TODOs see `AGENTS.md`; this file keeps the plan and decisions.

## 0a. Updates after 2026-12-07 (these override §0 and the rest)

- **One visual variant** (G Červená: white + one red, wavy edges, no logo for now); the other six were removed
  (git history, commit `1d36b53`). Dates are merged into the sign-up section, no countdown, no big opening button.
- **Cutover done**: the old WordPress is in `/www/wordpress-old/` (blocked from the web), the static site is in
  `/www/`. The database was not touched and is not needed for the new site.
- **Deploy**: GitHub Actions uploads to Lebeda over FTPS on every push to `main` (sync-state seed workaround).
- **Team**: two groups (`tym`, `hoste` = "Koho také můžeš potkat", plus the hidden `historie`) via the dropdown
  "Skupina"; guest medallions from `Instruktorské medailonky.md`.
- **Repo is public** (the "private repo" recommendation in §2 was not followed).
- **CMS login**: skautIS through a PHP bridge (separate repository `skautis-sveltia-bridge`; built 2026-12-08, not yet live: see `AGENTS.md` §6). The design in §10.2 below is superseded: the bridge no longer proxies GitHub, it hands the CMS a GitHub App token.

## 0. Decisions after review (2026-12-03)

These override the sections below where they conflict. Details: `research/plan-review.md`.

- **The course is now VLK Corda 2027** (pilot vůdcovský lesní kurz, new education model;
  kurzy.skaut.cz event 3672). Men 17–22, 4 200 Kč, 28 places + 5 substitutes;
  30. 7.–8. 8. Proseč, 27.–31. 10. Stěžery, 26.–28. 11. Lanškroun (exam 27. 11.).
  **Sign-up opens 17. 12. 2026 at 18:00.**
- **No skautIS bridge at launch**: editors use GitHub accounts; the bridge (§10) is postponed.
- **v1 blocks**: úvod, rychlá fakta, přihlašování (countdown), zaměření, text a fotka, ročník,
  přihláška, tým, Instagram (link + own photos, no feed), FAQ, kontakt. Historie later.
- **No per-block colour/shape pickers**: one palette per site; backgrounds alternate
  automatically, a block can only be marked as emphasised (`pozadi: tmave`).
- **Sign-up state** is computed from date-times (plus a manual override) at build time and
  live in the browser; the link always points to the kurzy.skaut.cz listing.
- **Team**: the 2026 team is kept for now; Kubík is the new vůdce kurzu.
- **Instagram** (@vlkcorda): no other course site embeds a feed (`research/instagram.md`);
  launch with links and a strip of our own photos; a build-time feed is optional later.
- **Visual direction**: three variants at `/varianty/` (A Les, B Oheň, C Mozaika) to choose from.
- **No duplication** (2026-12-04): each fact has one home on the page – numbers in *Fakta*,
  dates in *Termíny*, sign-up state + conditions in *Přihláška*, contacts + Instagram in
  *Zůstaň v kontaktu*; the footer only has logos. The old WordPress structure is not a template.
  FAQ is hidden until the team supplies questions not answered elsewhere.
- **Instructor stories** are kept verbatim from the 2022/2023 site (`pribeh` in `data/tym.yaml`),
  shown in a popup card ("Kdo to je?").
- **New logo** (WIP, red heart + lily, matches SGM palette 3) replaces the old badge.
- **Hosting now**: public repo `corda-cz/web`; GitHub Actions builds every push and deploys a
  noindex preview to GitHub Pages; the FTP job is ready but off until secrets are set.
- **Editor conflicts**: rely on Sveltia's built-in checks (warns before overwriting a changed
  file; GitHub rejects stale commits). Team stays in one file – accepted.
- **FTP**: see `research/lebeda-ftp.md` (host `lebedahosting.cz`, port 21, credentials managed in
  the Lebeda admin, not in WordPress).

## 1. Goal and scope

Replace the broken WordPress site at `corda.skauting.cz` with a fast, mostly static
landing page that non-technical team members can edit in the browser, styled according
to *Skautský vizuální styl* (SVS), hosted on Lebeda Hosting.

**In scope**

- One-page landing site (homepage made of editable blocks) + a few subpages (Historie, optional others).
- Current team ("Tým"), information about the current year ("Ročník": dates, places, sign-up).
- Instagram feed (latest posts, rehosted at build time).
- Web editor in Czech for non-technical editors, with skautIS login.
- Automated build and deployment, documentation for editors and the maintainer.
- Migration of existing content (texts, photos, Historie, team) and old URLs.

**Out of scope (for now)**

- Blog/news, member-only content, registration forms (sign-up stays in skautIS / kurzy.skaut.cz).
- Analytics (can be added later with a privacy-friendly tool).
- Multilingual content.

## 2. Decisions

| Area | Decision | Why |
|---|---|---|
| Site generator | **Hugo** (extended edition, pinned version; currently v0.171.0) | Single binary, no npm dependency tree, built-in image processing (resize/crop/WebP), very stable. |
| Editor (CMS) | **Sveltia CMS** (MIT; currently v5.2.0), served as static files at `/admin` | Form-based editing, block "page builder" via variable-type lists, Czech UI (`cs` locale exists), every save is a git commit. |
| Source hosting | **GitHub** (private repo in a dedicated organisation) | Smoothest Sveltia + Actions integration. Not a hard lock-in: Sveltia also supports GitLab and Forgejo; content is plain Markdown/YAML. |
| Build & deploy | **GitHub Actions** → FTP(S) upload to Lebeda | Lebeda has no SSH/Node/exec, so the build runs in CI. |
| Runtime hosting | **Lebeda Hosting** (existing `corda.skauting.cz` hosting + a separate test hosting) | Free, skaut-operated, custom `*.skauting.cz` domains, PHP available for the small auth bridge. |
| Editor login | **skautIS** via a small PHP bridge on Lebeda (phase 5); GitHub login as fallback | Editors need no GitHub account; access follows skautIS identity. |
| Instagram | Build-time fetch of the latest posts, images rehosted and resized by Hugo | No third-party scripts or cookies for visitors; site keeps working if the feed fails. |
| Styling | Plain CSS with custom properties (no Sass, no CSS framework) | Fewest dependencies; SVS tokens in one file. |

Repository visibility: **private** is recommended. Team photos and names live in git history; a
private repo makes removal requests (GDPR) less urgent to handle via history rewrite. GitHub
Actions' free private-repo minutes are far above our needs (a build takes about a minute).

## 3. Architecture

```mermaid
graph TD
    ED[Editor in browser] --> ADM[corda.skauting.cz/admin - Sveltia CMS]
    ADM -->|sign in| BR[PHP auth bridge on Lebeda]
    BR -->|redirect| IS[skautIS login]
    IS -->|token| BR
    ADM -->|API calls via bridge| BR
    BR -->|GitHub App token, one repo only| GH[GitHub repository]
    GH -->|push to main / daily schedule| CI[GitHub Actions: Hugo build]
    IG[Instagram feed] -->|fetched at build| CI
    CI -->|FTPS sync| WWW[Lebeda /www - static HTML, CSS, images]
    V[Visitors] --> WWW
```

Key property: **visitors only ever receive static files.** PHP is used solely by the auth
bridge under `/auth/`. If the bridge, GitHub, CI or Instagram break, the live site keeps
working; only editing or publishing is affected.

## 4. Prerequisites and accounts (people tasks)

| # | Task | Who | Needed for |
|---|---|---|---|
| P1 | Identify the admin of the current Lebeda hosting; get FTP credentials (and confirm whether FTPS is supported) | Course leadership | Backup, deploy |
| P2 | Download a full backup (files + database) of the current site from the Lebeda admin | Hosting admin | Migration, safety |
| P3 | Request a new test hosting, e.g. `corda-test.skauting.cz` (no WordPress) | Hosting admin | Staging |
| P4 | Create a GitHub organisation for the course (e.g. `clk-corda`), with at least 2 owners | Maintainer + 1 deputy | Repo, CI, GitHub App |
| P5 | Apply for a skautIS **test** App ID at `ws.skautis.cz` ("Žádost o povolení aplikace"); later the production one | Course leader (skautIS account) | Phase 5 |
| P6 | Switch the course Instagram account to Business/Creator (if not already) | Instagram account owner | Phase 6 |
| P7 | Collect the list of editors (skautIS identity) and get consent of team members to publish their photo, nickname and text | Course leadership | Phases 4–5 |
| P8 | Provide source files of the Corda logo (SVG/PNG in high resolution) and good photos | Team | Phase 2 |

P5 approval time is unknown and done manually by the skautIS team, so it should be started first.

## 5. Repository layout

```
corda/
├── PLAN.md                     this document
├── README.md                   maintainer guide (setup, deploy, runbook)
├── docs/
│   └── navod-pro-editory.md    editor guide in Czech (with screenshots)
├── hugo.toml                   site configuration
├── content/
│   ├── _index.md               homepage: list of blocks (front matter)
│   └── historie.md             subpage(s), Markdown
├── data/
│   ├── nastaveni.yaml          site settings: contacts, social links, SEO, footer
│   ├── rocnik.yaml             current year: dates, places, sign-up state and links
│   └── tym.yaml                team members (ordered list)
├── assets/
│   ├── css/                    tokens.css (SVS), base.css, blocks.css
│   ├── svg/                    organic shapes, decorative symbols
│   └── media/                  images uploaded via the CMS (processed by Hugo)
├── layouts/
│   ├── _default/               baseof.html, single.html
│   ├── index.html              renders homepage blocks
│   └── partials/blocks/        one template per block type
├── static/
│   ├── admin/                  index.html + config.yml (Sveltia)
│   ├── .htaccess               redirects, caching, security headers
│   └── robots.txt
├── auth/                       PHP auth bridge (phase 5), deployed to /www/auth/
└── .github/
    ├── workflows/              build-deploy.yml, scheduled.yml
    └── dependabot.yml
```

Note: CMS uploads go to `assets/media/`, not `static/`, so Hugo can resize and convert them.
Templates load them with `resources.Get`.

## 6. Content model

All labels in the CMS are in Czech. Fields marked * are required.

### 6.1 Nastavení webu (`data/nastaveni.yaml`, singleton)

- Název webu*, podtitul, popis pro vyhledávače*, obrázek pro sdílení (OG image)
- Kontaktní e-mail*, pořadatel (jednotka, adresa), odkazy na sociální sítě (Instagram, Facebook)
- Patička: text, odkazy
- Oznámení (optional banner): text, odkaz, zobrazit od–do

### 6.2 Ročník (`data/rocnik.yaml`, singleton)

- Rok*, motto/název ročníku
- Části kurzu (list): název* (e.g. "Jarní víkend"), od*, do*, místo, poznámka
- Přihlašování: stav (`připravujeme` / `otevřeno` / `uzavřeno`), otevírá se, uzavírá se, odkaz na přihlášku*
- Pro koho (rich text), cena, co s sebou / další info (rich text)

Date-driven states (e.g. "Přihlašování otevřeno") are computed at build time; a daily scheduled
build keeps them current without anyone editing anything.

### 6.3 Tým (`data/tym.yaml`, singleton with an ordered list, drag & drop reorder)

- Přezdívka*, jméno (optional)
- Role* (select: vůdce kurzu, zástupce, instruktor/ka, MTZ, kuchař/ka, jiné + custom text)
- Fotka* (hint: portrait, at least 800 px; Hugo crops all photos to the same square/ratio, so cards are always consistent)
- Krátký popis (max ~300 characters)
- Zobrazit (toggle; lets editors hide someone without deleting)

### 6.4 Homepage (`content/_index.md`, singleton with a variable-type block list)

Common options on every block:

- Nadpis sekce, kotva (anchor), **zobrazit v menu** + text v menu (menu is generated from blocks)
- **Barevné schéma** (select from SVS-based schemes, see 7.2), **tvar** (organic shape variant), skrýt blok

| Block | Fields | Notes |
|---|---|---|
| Úvod (hero) | logo/obrázek, nadpis*, podnadpis, fotka na pozadí, tlačítko (text + odkaz) | Button can auto-link to the sign-up when open. |
| Zaměření kurzu | list of 2–6 tiles: fotka/ikona, název*, krátký text | Replaces current Zážitek / Duchovno / Praktičnost / Společenství. |
| Text a fotka | nadpis, text (rich text), fotka, strana fotky (vlevo/vpravo) | General-purpose block. |
| Ročník | intro text; data from `rocnik.yaml` | Dates timeline + sign-up state. |
| Tým | intro text; data from `tym.yaml` | Card grid. |
| Citáty | list: text*, autor (přezdívka, ročník) | Participant testimonials. |
| Časté otázky | list: otázka*, odpověď* | Accessible accordion (`<details>`). |
| Galerie | list of photos with captions, or a link to an external album | Kept small; large albums stay on Google Drive/Zonerama. |
| Instagram | nadpis, počet příspěvků | Hides itself gracefully if the feed is unavailable. |
| Výzva (CTA) | nadpis, text, tlačítko | E.g. "Přihlas se do …". |
| Kontakt | intro text; data from `nastaveni.yaml` | |

New block types are a maintainer task (template + CMS config), roughly an hour each.

### 6.5 Stránky (`content/*.md`, collection)

Title*, text (rich text with images), show in menu. Initially only **Historie** (migrated).
URL of Historie stays `/historie/`.

## 7. Visual style (SVS) implementation

Source: Křižovatka "Základní prvky Skautského vizuálního stylu" + Skautský grafický manuál.

### 7.1 Typography

- Headings: **SKAUT Bold** (capitals only, never for paragraphs).
- Body text and subheadings: **TheMix** (400, 400 italic, 700, 700 italic).
- Loaded from the official `https://cdn.skauting.cz/fonts/fonts.css`, with `font-display: swap`
  and a system-font fallback stack.

### 7.2 Colours

- Take the 4 low-contrast "tone-in-tone" palettes from chapter 8 of the manual and define them
  as CSS custom properties in `assets/css/tokens.css`.
- Avoid pure black; use dark shades of the palette instead.
- The logo palette (contrasting blue/orange) is not used for general UI.
- Offer editors 3–5 named schemes per block (e.g. světlé, zemité, lesní, tmavé; final names
  and values after extracting the palettes).
- **Check every scheme for WCAG AA text contrast**; muted palettes can fail it, so adjust
  text shades where needed.

### 7.3 Shapes and layout

- Organic, rounded shapes (SVG blobs from the SVS Google Drive or drawn to match) as
  backgrounds for photos and text; no sharp rectangles; generous whitespace; shapes never
  overlap each other.
- Loose, mosaic-like arrangement of tiles and photos rather than a rigid grid where it fits.
- Larger text blocks in regular shapes with rounded corners.

### 7.4 Logos

- Corda logo is the primary identity on the page; the skaut logo appears separately
  (footer, as the umbrella organisation), never side by side as an equal partner.
- Respect minimum size and clear zone; no recolouring.

### 7.5 Images and performance

- Hugo generates responsive sizes (`srcset`) in WebP with JPEG fallback; lazy loading below the fold.
- Targets: Lighthouse ≥ 95 for Performance, Accessibility, Best Practices and SEO; homepage
  transfer < 1 MB on first load; no third-party requests except the skaut font CDN.

### 7.6 Design review

Before building all blocks, prepare a static mock of the hero + Zaměření + Tým with
2 colour scheme variants and get feedback from the team.

## 8. CMS configuration (Sveltia)

- `static/admin/index.html` loads Sveltia pinned to major version 5 (`@sveltia/cms@5`).
- UI locale: Czech.
- Collections as in section 6; field hints written in plain Czech (e.g. recommended photo size).
- Media: global media folder `assets/media`; per-field limits on file size; enable Sveltia's
  upload image transformation (resize/convert) if it fits our setup (to verify).
- Commit messages in Czech including the editor's name, e.g. `Úprava: Tým (Kuba)`.
- Custom preview styles so the editor preview uses SVS fonts and colours (approximate, not
  the real page; the real result is visible after publishing).
- Editorial workflow off at launch (save = publish in ~1–2 minutes). Can be enabled later
  together with a preview deployment to the test hosting.

## 9. Build and deployment

### 9.1 Workflows

**`build-deploy.yml`**, triggered by a push to `main` or manually:

1. Check out the repo; restore the Hugo cache (remote resources, processed images).
2. Install the pinned Hugo extended version.
3. `hugo --minify --environment production`.
4. Run `htmltest` (or equivalent) for broken internal links and missing images.
5. Build the PHP auth bridge: `composer install --no-dev` (phase 5).
6. Sync `public/` and `auth/` to Lebeda `/www/` over **FTPS** (`SamKirkland/FTP-Deploy-Action`,
   incremental sync), excluding the private config directory.

**`scheduled.yml`** runs daily (early morning). It rebuilds and deploys so date-based states
and the Instagram feed stay fresh. On failure it notifies the maintainers (GitHub's default
e-mail on workflow failure).

### 9.2 Environments

| Environment | Branch | Target | Indexing |
|---|---|---|---|
| Test | `main` until launch | `corda-test.skauting.cz` | `noindex` + robots disallow |
| Production | `main` after launch | `corda.skauting.cz` | indexed |

After launch, the test hosting stays available for trying out design changes from a branch.

### 9.3 Secrets (GitHub Actions)

FTP host/user/password for each environment and the Instagram/feed credentials.
Nothing secret goes into the repository.

### 9.4 Server configuration (`static/.htaccess`)

- Force HTTPS and the canonical host `corda.skauting.cz`.
- 301 redirects for old WordPress URLs (`/blog/`, `/?p=…`, `/feed/`, `/wp-*`) to `/` or the
  matching new page.
- Long cache headers for fingerprinted CSS and images; short ones for HTML.
- Security headers (CSP allowing only self + `cdn.skauting.cz` fonts; `X-Content-Type-Options`,
  `Referrer-Policy`). A separate, looser CSP for `/admin/`.
- Deny web access to the private config directory and to `/auth/` internals.

### 9.5 Dependency updates

- Dependabot for GitHub Actions versions and Composer (auth bridge).
- Hugo version bumped manually or via a Renovate rule a few times a year; a failing build never
  affects the live site.

## 10. Authentication

### 10.1 Phase A: maintainer only (phases 1–4)

The maintainer signs in to Sveltia with a fine-grained GitHub personal access token
(Sveltia's "Sign in with token"). No extra infrastructure.

### 10.2 Phase B: skautIS bridge (phase 5)

> **Superseded (2026-12-08).** The bridge was built as a separate repository, `skautis-sveltia-bridge`, with a
> different design than the proxy described below: it implements the sign-in part of Sveltia's *Additions* protocol
> (`auth_type: additions`), so no GitHub traffic passes through Lebeda and it uses no `skaut/Skautis` library. Why:
> its `docs/decisions/0001-speak-the-additions-protocol.md`. The text below is kept as history.

A small PHP application in `/www/auth/` using the official `skaut/Skautis` library
(BSD-3, needs PHP 8.4+ with the SOAP extension; Lebeda offers PHP 8.4/8.5).

Flow:

1. Sveltia's "Přihlásit se" opens the bridge in a popup (`base_url` points to `/auth`).
2. The bridge redirects to the skautIS login page with our App ID.
3. skautIS posts the login token back; the bridge reads the user's identity
   (`UserDetail` → person ID, `PersonDetail` → name).
4. The bridge checks the person against the **allowlist of editors** stored in the private
   config on the server.
5. On success, the bridge issues an opaque, short-lived session token and returns it to Sveltia
   using the Decap/Netlify-compatible popup message.
6. Sveltia is configured with `api_root` (and `graphql_api_root`) pointing to the bridge's
   proxy endpoint. The proxy:
   - validates the session token,
   - forwards the request to the GitHub REST/GraphQL API using a **GitHub App installation
     token** (only this one repository, contents + metadata permissions),
   - answers `GET /user` with the skautIS person's name, so commit messages show who edited,
   - logs who changed what (outside the web root).

GitHub App private key, skautIS App ID and the editor allowlist live in a private config file
on Lebeda outside `/www` (location to verify). The GitHub token never reaches the browser.

Work items:

- [ ] Get the skautIS test App ID; register return URL `https://corda-test.skauting.cz/auth/callback`.
- [ ] Create the GitHub App in the course org; install it on the repo only.
- [ ] Implement login, callback, logout, session store (file-based), proxy (REST + GraphQL), `/user` emulation.
- [ ] Raise PHP upload limits via `.user.ini` for photo uploads (e.g. 32 MB).
- [ ] Test end to end in Sveltia: sign in, edit text, upload a photo, reorder the team, sign out, session expiry.
- [ ] Switch to the production App ID and production URL.

**Risk:** Sveltia's compatibility with a proxied API must be proven early. Build a throwaway
spike (login + one edit + one upload) before implementing everything.

**Fallback:** if the proxy approach doesn't work, use a standard GitHub OAuth endpoint (small PHP
script on Lebeda, or Sveltia's authenticator); editors then need GitHub accounts, which is an
inconvenience but not a blocker.

Later option: instead of a manual allowlist, authorise people listed in the course team in
skautIS (VzA "Instruktoři a tým"), so access follows the team each year. Whether the API
exposes this still needs checking.

## 11. Instagram

Preferred option, **simplest to maintain**: Behold.so free JSON feed (6 latest posts, refreshed
daily, needs a Business/Creator account).

- Hugo fetches the JSON and images at build time (`resources.GetRemote` + `try`), resizes the
  images and serves them from our domain.
- If the fetch fails, the build uses the cached copy; with no cache the block shows only a
  "Sleduj nás na Instagramu" link.

Alternative (no third-party feed service): Instagram API with Instagram Login and a long-lived
token. The scheduled workflow refreshes the token before its 60-day expiry and stores it back as
a secret using the GitHub App. More moving parts, so only if Behold is not acceptable.

## 12. Content migration

1. **Backup (P2)**: Lebeda files + database dump, stored outside the repo by the leadership.
2. Export pages via the WordPress REST API (Domů, Historie; plus the 3 old posts if wanted).
3. Download the media library (93 items); keep only what's used; re-crop and compress the originals.
4. **Team**: the current homepage stops rendering before the team section, so the data has to
   come from the WP admin (Customizer widgets) or the database dump (`wp_options`, Zerif team
   widget entries). Then update it with the team for the current year.
5. Write current-year content (`rocnik.yaml`) with the team.
6. Review all texts for currency (ročník 2026 vs 2027).

## 13. Phases and milestones

Elapsed time is driven mostly by approvals (skautIS App ID, hosting) and team feedback.
Effort estimates are for agent-assisted implementation plus maintainer review.

| Phase | Deliverable | Acceptance criteria | Effort |
|---|---|---|---|
| 0. Prerequisites | P1–P8 started, backup done | Backup downloaded and verified; FTP to test hosting works | People tasks |
| 1. Skeleton & pipeline | Repo, Hugo skeleton, CI build + FTPS deploy to test hosting, `.htaccess`, robots | Push to `main` updates `corda-test.skauting.cz` within ~2 min; failed build doesn't deploy | ~0.5 day |
| 2. Design system | SVS tokens, fonts, shapes, base layout, hero + Zaměření + Tým mock in 2 colour variants | Team picks a variant; contrast passes AA | ~1 day + feedback |
| 3. Blocks & CMS | All block templates, content model, Sveltia config (Czech), preview styles | Maintainer can build the whole homepage in `/admin` without touching code | ~1–1.5 days |
| 4. Content migration | Real content, photos, Historie, redirects | Content reviewed by course leadership | ~0.5 day + content work |
| 5. skautIS login | Spike, then full bridge; editor allowlist | A non-maintainer signs in with skautIS, edits and uploads; changes go live | ~1–2 days + App ID wait |
| 6. Instagram & daily build | Feed block, scheduled workflow | Feed shows the latest posts; feed failure doesn't break the build | ~0.5 day |
| 7. QA & handover | Lighthouse/a11y checks, editor guide, maintainer README, usability test | 2 non-tech team members complete 3 tasks without help (see 14) | ~1 day |
| 8. Launch | Production deploy, old WordPress removed, monitoring | `corda.skauting.cz` serves the new site; old URLs redirect | ~0.5 day |

Phases 5 and 6 can run in parallel with 2–4 once their prerequisites arrive.

## 14. QA and acceptance

- Automated per build: broken-link check.
- Before launch: Lighthouse (mobile) ≥ 95 in all categories; keyboard navigation; screen-reader
  labels and alt texts; responsive check (360 px, tablet, desktop); colour contrast; HTML validity.
- **Editor usability test** (the real success criterion). Two team members who have never seen
  the CMS do these tasks with only the Czech guide:
  1. Replace a team member's photo and edit their text.
  2. Change the dates of the summer part and set sign-up to "otevřeno" with a new link.
  3. Hide one homepage block and reorder two others.

  Fix whatever confused them.

## 15. Launch (cutover)

Preferred: reuse the existing hosting, which avoids domain juggling and approval waits.

1. Freeze edits on the old site; take a final backup.
2. Via FTP, move the WordPress files out of `/www` (keep the archive; keep the database for 30 days).
3. Point the production deploy secrets to the existing hosting; run the deploy.
4. Verify the homepage, `/historie/`, redirects, `/admin` login and `/auth` on the production
   domain; switch skautIS to the production App ID / return URL.
5. Submit the sitemap in Google Search Console / Seznam (optional).
6. After 30 days, drop the old database and archived files.

Alternative if FTP access to the old hosting can't be obtained: launch on the new hosting and
follow Lebeda's documented procedure (delete old hosting, add `corda.skauting.cz` as an alias).
This causes downtime between deletion and alias.

## 16. Maintenance runbook (after launch)

| Task | When | Who |
|---|---|---|
| Renew Lebeda hosting (else it gets blocked, then deleted after 30 days) | Yearly; calendar reminder | Hosting admin |
| Update content (new ročník, team, dates) | As needed; checklist in the editor guide | Editors |
| Add/remove editors (allowlist) | When the team changes | Maintainer |
| Merge Dependabot PRs; bump Hugo | A few times a year | Maintainer |
| Check failed scheduled builds | When GitHub e-mails | Maintainer |
| Renew Instagram connection if the feed service asks | Rarely | Instagram owner |
| Check the Lebeda PHP version is still supported (only the auth bridge depends on it) | Yearly, with hosting renewal | Maintainer |

Bus factor: at least two GitHub org owners and two people with Lebeda admin access.
The maintainer README documents how to rebuild everything from scratch.

## 17. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| skautIS App ID approval is slow | Editors can't log in with skautIS at launch | Apply first (P5); launch with GitHub-login fallback if needed |
| Sveltia doesn't work fully through the API proxy | skautIS login approach fails | Early spike in phase 5; fallback to GitHub OAuth |
| Lebeda has no FTPS | FTP credentials sent unencrypted from CI | Ask Lebeda support; use a dedicated FTP account; rotate credentials |
| Muted SVS palettes fail contrast | Accessibility issues | Contrast check in phase 2; darker text shades |
| Editors upload huge photos | Slow uploads, big repo | Field hints, file size limits, upload transformation, Hugo resizing |
| Team data lost on the old site | Missing team section | Extract from the DB backup; worst case, re-collect from the team |
| Behold changes its free plan | Feed stops | The block degrades to a link; switch to the direct API |
| Maintainer leaves | Nobody can change the design | Two org owners, README, simple stack (Hugo + YAML + CSS) |

## 18. Open questions

1. Who administers the current Lebeda hosting, and can we get FTP access (and FTPS)?
2. Who is the long-term maintainer and their deputy?
3. GitHub organisation name? Private repo OK?
4. Instagram handle; is it (or can it become) a Business/Creator account?
5. Which year is current on the site at launch (2026 or 2027), and who provides the content?
6. Who should be able to edit (names → skautIS identities)?
7. Do all team members consent to publishing their photo and text?
8. Do we have the Corda logo in vector form (SVG/PDF)?
9. Any other pages wanted besides Historie (e.g. "Pro rodiče", FAQ as a page)?
10. Keep the 3 old posts from 2019–2020 (location posts), or drop them?

## 19. Assumptions to verify during implementation

- Lebeda FTP layout: a directory outside `/www` exists and is not web-accessible (for private config).
- Lebeda has the PHP SOAP extension. Likely, because the current WordPress loads the skautIS
  plugin, but not confirmed.
- `.htaccess` features (mod_rewrite, headers) are enabled on Lebeda's Apache.
- Sveltia upload image transformation options fit our media setup.
- Sveltia works with `api_root` pointing to a same-origin proxy (spike in phase 5).
- Behold JSON includes image URLs usable with Hugo's `resources.GetRemote`.
