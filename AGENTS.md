# AGENTS.md – guide for agents (and humans) working on this repo

Website of **VLK Corda** (vůdcovský lesní kurz, Junák – český skaut), to be served at
`corda.skauting.cz`. Static site: **Hugo** + **Sveltia CMS** (`/admin/`) + **GitHub Actions**
(GitHub Pages preview now, FTP to Lebeda Hosting later).

- Repo: https://github.com/corda-cz/web (public, branch `main`)
- Preview: https://corda-cz.github.io/web/ (not indexed; variant switcher at the bottom)
- Editor: https://corda-cz.github.io/web/admin/
- Plan and decision history: `PLAN.md` (§0 has the current decisions; the rest is the original plan)

Read this file fully before editing. Keep it up to date when you change how things work.

---

## 1. Ground rules

1. **Never invent facts.** Dates, prices, conditions, names and roles come from the official
   course listing (kurzy.skaut.cz, event **3672**, see §8) or from the team. If you need a fact
   you don't have, leave a `TODO` and ask. (A made-up "pre-course tasks" step and a team intro
   claiming instructors are graduates were already removed once.)
2. **Each fact has exactly one home on the page** (the owner asked for no duplication):
   - numbers (age, boys only, price, capacity, year) → block `fakta` (data from `rocnik.yaml`)
   - dates of the course parts → block `rocnik`
   - sign-up state, countdown, conditions → block `prihlaska`
   - e-mail, Instagram, Facebook, photo strip → block `spojeni`
   - footer → logos only
3. **Instructor stories (`pribeh` in `data/tym.yaml`) are verbatim** from the 2022/2023 site.
   Do not edit, shorten or "fix" them. New stories come only from the team.
4. **Czech copy must sound human.** Short, concrete, no marketing filler or AI-ish phrases
   (e.g. "Připrav si přístup a buď u toho hned na začátku" was rejected). No urgency claims
   ("places fill up fast") unless the team confirms them. Corda is a course with a long tradition
   (since 1998); from 2027 it runs as a *vůdcovský* course under the new education model – never
   word it as if the course were new.
5. **Skautský vizuální styl (SVS):** fonts SKAUT Bold (headings, uppercase) + TheMix (text) from
   `cdn.skauting.cz`; muted SGM palettes (base: palette 3 "Přírodní", which matches the new logo);
   rounded/organic shapes; **no text over photos**; skaut logo in the footer, separate from the
   Corda logo; no per-block colour/shape pickers for editors.
6. **Personal data:** the repo is public. `research/` (old participant lists, profiles, contacts)
   is git-ignored and must stay out of the repo. Team members' consent to publication is not yet
   verified (see TODOs).
7. Keep it simple: no npm, no CSS framework, no JS beyond `layouts/_partials/skript.html`.

## 2. Layout of the repo

```
hugo.toml                     site config (default variant: params.varianta)
content/_index.md             homepage = ordered list of blocks (front matter `bloky`)
content/varianty/*.md         one page per visual variant (A les, B ohen, C mozaika, D stezka, E srdcari, F mysak, G cervena)
data/rocnik.yaml              current year: parts, sign-up, conditions, price…
data/tym.yaml                 team (ordered list; `pribeh` = verbatim story)
data/nastaveni.yaml           site settings: name, logos, contacts
assets/css/base.css           all components + design tokens (CSS custom properties)
assets/css/varianty/*.css     per-variant tokens and overrides
assets/media/{foto,tym,logo}  images (processed by Hugo; CMS uploads land here)
layouts/baseof.html           page shell (fonts, CSS, sign-up data attributes, switcher)
layouts/home.html             homepage → partial bloky.html
layouts/varianty/*.html       variant pages + overview
layouts/_partials/bloky.html  renders the block list (see §3)
layouts/_partials/bloky/*.html one template per block type (shared by all variants)
layouts/_partials/bloky-<varianta>/*.html  optional per-variant replacement of a block template
layouts/_partials/*.html      helpers: obr (images), termin/datum-cas (Czech dates),
                              stav-prihlasovani + skript (sign-up state), hlavicka, paticka,
                              tlacitko-prihlasky, prepinac-variant
static/admin/                 Sveltia CMS (index.html + config.yml)
.github/workflows/web.yml     build + Pages + FTP
scripts/                      install-hugo.sh, nahledy.sh/.py (screenshots)
```

## 3. How the homepage works

- `content/_index.md` → `bloky:` list. Each item has `typ` (= template name in
  `layouts/_partials/bloky/<typ>.html`) and block-specific fields.
- Common optional fields: `kotva` (anchor id), `menu` (text in the main menu – the menu is
  generated from blocks that have it), `skryt: true` (hide), `pozadi: tmave` (emphasised background).
- Backgrounds alternate automatically `svetle`/`tonovane` (hero excluded); templates receive
  `dict "b" <block> "ton" <tone>`.
- Blocks `fakta`, `rocnik`, `prihlaska`, `tym` render data from `data/*.yaml`; the block itself
  only holds the heading/anchor.
- Current block types: `uvod`, `fakta`, `zamereni`, `rocnik`, `prihlaska`, `tym`, `text_foto`,
  `faq` (currently hidden, no questions yet), `spojeni`.

### Variant-specific block markup
`bloky.html` uses `bloky-<varianta>/<typ>.html` when it exists, otherwise `bloky/<typ>.html`
(variant B `ohen` replaces `uvod`; variant E `srdcari` replaces `uvod`, `rocnik`; variant G `cervena` replaces `uvod`, `fakta`, `rocnik` (renders nothing), `prihlaska` (dates + sign-up in one red section, no countdown), `text_foto` (on red), `spojeni` (on white); variant F `mysak` replaces `uvod`, `fakta`, `rocnik` (reuses E's); variant D `stezka` replaces `uvod`, `zamereni`, `rocnik`, `tym`, `text_foto`). The data and the
CMS are the same for every variant, so a variant is a pure presentation choice. Use
`templates.Exists "_partials/…"` (not `partials/…`) for such checks in Hugo ≥ 0.146.

### Anchors and the sticky header
`html { scroll-padding-top: var(--hlavicka-v) }` (base.css) must equal the sticky header height, so a
menu click lands flush under it. Variant D sets it to 0 on desktop (side rail, no top bar).
Change the token when you change the header height.

### Adding or changing a block type (3 places, keep in sync)
1. Template `layouts/_partials/bloky/<typ>.html` (use `.b` and `.ton`).
2. CMS: add a `types:` entry under singleton `uvodni` → field `bloky` in `static/admin/config.yml`
   (reuse YAML anchors `*kotva *menu *nadpis *skryt *fotky`).
3. Content: add the block to `content/_index.md` if it should appear. Styles go to `base.css`
   (+ variant overrides if needed).

### Sign-up state
- `data/rocnik.yaml` → `prihlasovani`: `rezim` (`auto` | `otevreno` | `naplneno` | `uzavreno`),
  `od`, `do` (ISO date-time with offset, Europe/Prague), `odkaz` (kurzy.skaut.cz link, used everywhere).
- `stav-prihlasovani.html` computes the state at build time; `skript.html` recomputes it every
  second in the browser and runs the countdown. Elements with `data-kdyz="<state>"` are shown only
  in that state (CSS in `base.css`). Manual `rezim` wins over dates.
- The daily scheduled build keeps the build-time state current.

### Images
- Always render through `partial "obr.html" (dict "src" … "alt" … "pomer" "1:1" "sirky" (slice …) "sizes" …)`.
  It resizes to WebP with `srcset`, lazy-loads, and **fails the build if the file is missing**.
- Paths in data are relative to `assets/` (`media/foto/x.jpg`). The CMS writes them with a
  leading slash (`/media/…`); `obr.html` strips it, so both forms work. Use
  `strings.TrimPrefix "/"` if you call `resources.Get` yourself.
- Logo: `media/logo/vlk-corda.png` (full, WIP design), `vlk-corda-srdce.png` (heart only, for
  header/favicon), `vlk-corda-original.png` (as received). Final logo should be SVG.

### Team cards
- Two groups in one list (`data/tym.yaml`): field `skupina` = `tym` (default, section "Kdo stojí za Cordou")
  or `hoste` (second group, heading from the block field `nadpis_hoste`, "Koho také můžeš potkat") or `historie`
  (people who appeared at the course in the past; kept in the data, never shown).
  In the CMS it is a dropdown "Skupina", so moving a person = changing that one option; order inside a
  group = order in the list. Shared template `layouts/_partials/tym-clen.html`; `bloky-stezka/tym.html`
  has its own markup but the same grouping.
- `role` is only for functions (vůdce kurzu, hospodář…); "instruktor"/"elév" are not written. `zamereni` ("oblast") is shown on every card.
- Guest portraits come from the old WordPress media library (2019–2026 uploads), consent not verified; James has none (only 169 px).
- Members without `foto` get a placeholder with the first letter of the nickname (new guests have no photos yet).
- `pribeh` is rendered with `markdownify` (so `~~strike~~` and `*italic*` work; a literal asterisk is written `\*`).
- Members with `pribeh` are `<button popovertarget>` cards opening a native `popover` dialog
  (no JS); a small "+" badge on the photo is the only hint. Others show `zamereni` instead.

## 4. Visual variants

- A `les` (cream, green, brick red – closest to SVS and the new logo), B `ohen` (dark brown,
  ochre, orange; headline across the page + row of four organic-shaped photos, terracotta-bar facts, photo-on-top
  focus cards, team as a roster of rows), C `mozaika` (white/blue, tilted tiles). A and C share one
  composition and differ in colours/shapes. **D `stezka`** differs in composition: fixed light side rail (logo, menu,
  sign-up button; top bar on phones), typographic opening + staggered photo strip, focus areas as
  large photos in a staggered two-column mosaic, dates as stops on a dotted trail, team as a "chronicle"
  with every description printed in full (no popup). Palette 3, green dominant, ochre colour
  blocks. Its layouts inside `<main>` use container queries (`container: strana`), because the
  rail takes viewport width. **E `srdcari`** follows the Instagram visuals of @vlkcorda: brick red
  `#a3201a` + white only, centred poster-style opening on red, photos in white organic frames,
  wavy edges around red sections, facts as outlined cards, dates as white cards with a red header band.
  **F `mysak`** = mix of A and E, following the team's sketch: beige opening (`#f6ebd8`, the light tone of A) in the order
  small line "Pilotující vůdcovský lesní kurz" / big CORDA / "Rok 2027 | 30. ročník" / 4 photos / claim, then a red facts
  band, white Co je Corda, beige Termíny, red sign-up, white team, beige Sursum, white contact, red footer. Only white,
  beige and ONE red (`#a21f16`) as backgrounds; dark red `#732813` for text. No logo for now (header/footer templates skip it
  for `mysak`; the sketch showed it, so ask before re-enabling), wavy edges between all sections.
  **G `cervena`** = F with a stricter rule: every photo on white, ONE red (`#a21f16`) as the only background
  (facts band with gentle asymmetric waves, sign-up, Sursum corda, footer; the opening is all white and has no sign-up button (the header button and the red section carry it); the Sursum photo gets a white frame; "Termíny" is merged into the sign-up section – the `rocnik` block only supplies its heading/anchor); `#732813` only for text. Default for the homepage:
  `hugo.toml` → `params.varianta`. **G `cervena` is now the homepage** (2026-12-07); the other variants stay under `/varianty/` for comparison.
- Tokens (colours, radii, blob shapes) are CSS custom properties at the top of `base.css`;
  variant files override them and add layout tweaks. Team photo shape per card is `--tvar`.
- The switcher bar shows on `/varianty/*` and on every page of non-production builds.
- When a variant is chosen: set it as default, delete the other variant CSS/pages, the switcher
  and `content/varianty/`.

## 5. Build, preview, screenshots

```sh
scripts/install-hugo.sh          # pinned Hugo extended (v0.171.0) → .tools/hugo
.tools/hugo server               # http://localhost:1313/ (development env)
.tools/hugo --gc --minify        # production build → public/
scripts/nahledy.sh               # build + desktop/mobile screenshots → nahledy/
```

Environments: `production` (corda.skauting.cz, indexed), `nahled` (Pages preview, baseURL
`/web/`, noindex, switcher), `development` (`hugo server`, noindex). Anything not `production`
gets `noindex`.

Hugo notes: use `hugo.Data` (not `site.Data`, removed in v0.156); per-format image quality is in
`[imaging.webp]`. Always test the preview base path:
`.tools/hugo --environment nahled --baseURL https://corda-cz.github.io/web/ --destination <dir>`
and check that no root-relative URL lacks `/web/`.

Screenshots need Playwright in `.tools/venv` and Chromium in `.tools/pw` (see README); in a
minimal container the missing system libraries are extracted to `.tools/sysroot`.

## 6. CMS (Sveltia)

- `static/admin/index.html` loads `@sveltia/cms@5.3.0` from unpkg (TODO: vendor the file).
- `static/admin/config.yml`: backend `github`, repo `corda-cz/web`, branch `main`; singletons
  ordered by task (Ročník a přihlašování, Tým, Úvodní stránka, Nastavení webu); Czech labels and
  hints; uploads go to `assets/media/…`, resized in the browser to WebP ≤ 2400 px.
- UI language follows the browser (Czech browser → Czech UI); it can't be forced in config.
- **Keep config.yml in sync with templates and data.** After changing it, load `/admin/` in a
  headless browser and check the console for configuration warnings (an unquoted `:` inside a
  hint once broke the YAML). Snippet: see `scripts/nahledy.py` for the server setup, then
  `page.goto(".../admin/index.html")` and collect `console` messages of type warning/error.
- Login today: **personal access token** only ("Přihlásit se pomocí přístupového tokenu";
  fine-grained token for `corda-cz/web`, Contents read/write). The GitHub OAuth button needs an
  auth service – TODO. skautIS login is postponed (see PLAN §10).
- Conflicts: Sveltia re-checks the branch when an entry is opened, every minute and on save,
  warns when someone else changed the file, and GitHub rejects a commit if `main` moved. Unit of
  conflict = whole file (e.g. the whole team in `data/tym.yaml` – accepted by the owner).
- Local editing without GitHub: "Pracovat s lokálním repozitářem" in a Chromium browser. A
  Flatpak Chromium refuses the folder ("system files", `/run/user/…/doc` path is blocked) unless
  given `--filesystem` access to the project (see README).
- CMS saves commit straight to `main`: always `git pull --rebase` before pushing.

## 7. CI / deployment

`.github/workflows/web.yml` (triggers: push to `main`, pull requests, manual, daily 04:15 UTC):
- `build`: installs pinned Hugo, builds production (`public/`) and preview (`public-pages/`).
- `pages`: deploys the preview to GitHub Pages (main only).
- `ftp`: uploads `public/` to Lebeda over FTPS (main only, and only when repo variable
  `DEPLOY_ENABLED == 'true'`). The job runs in the `github-pages` environment (deployments limited
  to `main`), which holds the secrets `FTP_SERVER`, `FTP_USERNAME`, `FTP_PASSWORD`; the repo
  variables are `DEPLOY_ENABLED` and `FTP_DIR` (`/www/`). The owner enters secrets himself – never
  handle the FTP password in chat or in files. After the upload a step checks that the live site
  answers 200. Every CMS save therefore goes live within a minute or two.
- Actions are pinned to full commit SHAs (comment = version); Dependabot (monthly) proposes
  bumps. Verify a SHA matches the tag (`gh api repos/<owner>/<repo>/tags`).
- Gotcha: `runner.*` context is not available in job-level `env` (caused an "invalid workflow
  file" failure); set such values in a step (`>> "$GITHUB_ENV"`).

Lebeda (see `research/lebeda-ftp.md`, local only): FTP host `lebedahosting.cz`, port 21, FTPS,
user `corda`, web root `/www` (the static site; the old WordPress is in `/www/wordpress-old/`). FTP credentials are (re)generated by
the hosting "správce" in the Lebeda admin (skautIS login), not in WordPress.

State on 2026-12-05:
- The owner mounts the FTP via GVFS at `/run/user/1000/gvfs/ftps:host=lebedahosting.cz,user=corda`.
- Full file backup of the FTP account (WordPress, logs; 12 366 files, verified) is in
  `~/Projects/corda-zaloha/2026-12-05-ftp/` – outside the repo, contains `wp-config.php` secrets.
  The WordPress **database is not included** (needs the Lebeda admin backup or phpMyAdmin).
- The old homepage breaks because the Zerif theme's `sections/about_us.php` line 146 is a PHP 8
  fatal error (unparenthesized nested ternary), per `__log/error.log`.
- Test deploy: preview build (`--environment nahled --baseURL https://corda.skauting.cz/novy/`)
  copied to `/www/novy/` → https://corda.skauting.cz/novy/ (noindex). WordPress's `.htaccess`
  only rewrites non-existing paths, so the folder is served as is.

State on 2026-12-07 – **cutover done**:
- The whole old WordPress (incl. hidden `.htaccess`, saved as `htaccess-wordpress-original.txt`) was moved to
  `/www/wordpress-old/`, which has a deny-all `.htaccess` (remove it to make the archive reachable; WordPress
  will not work from that folder, because its address in the database is the web root). The new production
  build is in `/www/` (`index.html`, `css/`, `media/`, `admin/`, `varianty/`, `sitemap.xml`); `/www/novy/` is
  the old preview copy and can be deleted. Old WordPress URLs (e.g. `/historie/`) now return 404.
- http→https is **not** forced yet. Lebeda's FAQ describes `.htaccess` for aliases/redirects; an own rule
  untested – a wrong one makes a redirect loop (not committed; draft in `.tools/pending/`).
- Gotcha: the server blocked the maintainer's laptop IP (all ports, incl. FTP) shortly after many quick test
  requests to `wp-login.php`/`xmlrpc.php`/`wp-config.php`. Probably an automatic ban. Don't probe such URLs
  repeatedly; verify from the GitHub runner (the `ftp` job does) or from a phone. A hung `gvfsd-ftp` helper
  on the laptop may need `kill`.
- CI → FTP (2026-12-07): **works.** The first runs failed with `ECONNRESET (data socket)` right after
  `creating folder "admin/"` (known FTP-Deploy-Action issues #489, #508, #153: when the server has no sync-state
  file, the action's failed download of it breaks the next command). Fix: the `ftp` job first seeds a valid, empty
  `/www/.ftp-deploy-sync-state.json` with curl (only if missing). Run 47942830168 then uploaded 191 files and
  the live check returned 200. The action only deletes files that are listed in its state file, i.e. files it
  uploaded itself – `wordpress-old/`, `novy/` and anything else on the server are never touched. Deleting the
  state file on the server just causes a full re-upload.
- Historie page: rebuildable from `research/wp/pages/historie.md` + the file backup (not done).

## 8. Data sources

- Official course data: skautIS public WebApi used by kurzy.skaut.cz
  (`https://is.skaut.cz/WebApi`, app ID `cdb05684-3943-41e9-81d6-c1fb99599110` from their JS bundle):
  - `EventEducationCourse/Detail?ID=3672&ID_Application=…` – terms, places, price, conditions
  - `EventEducation/Detail?ID_EventEducationCourse=3672&ID_Application=…` – e-mail, team, exams
  - `Document/GetImage?ID=<doc>&ID_Application=…` – base64 images (logo, illustrative photos)
- Old content: Wayback captures of the 2022/2023 WordPress homepage (team stories), the old
  frame site www.corda.cz (≈2007–2021), live WordPress REST API. Extracts are in `research/`
  (local only, personal data).

## 9. Working in the Zed agent sandbox

- Writes to `.git` (commit, push, init) need an **unsandboxed** command; so do `gh` calls (the
  token lives in the system keyring over D-Bus). Ask the user before pushing.
- `/tmp` is cleared between terminal calls; `~/.cache` is read-only → export
  `HUGO_CACHEDIR=$PWD/.tools/hugo_cache` (the screenshot script does this).
- The GitHub MCP server is also authorised (user `lachmanfrantisek`, admin of org `corda-cz`).

## 10. Open TODOs

- [ ] Choose the visual variant, then remove the others (§4).
- [x] FTP access to Lebeda, file backup, test deploy to `/www/novy/` (2026-12-05).
- [x] Cutover to `/www`, WordPress moved to `/www/wordpress-old/` (2026-12-07); CI secrets set (environment `github-pages`).
- [ ] Database backup (optional, Lebeda admin → Zálohy; only needed to revive WordPress), HTTPS redirect, delete `/www/novy/`.
- [x] CI → FTP upload works (sync-state seed, 2026-12-07); `DEPLOY_ENABLED` is `true`.
- [ ] GitHub OAuth for the CMS login button (auth service); later possibly skautIS.
- [ ] Vendor Sveltia into `static/admin/` instead of loading from unpkg.
- [ ] Medailonky: `Instruktorské medailonky.md` (repo root, from the team) is the source of the guest stories. Pepe, Venda, Rys
      differ there from the 2022/2023 texts in `tym.yaml` – not applied yet, ask which version is current. `gen. Blesk` and `Dominik`
      have no text there (not added). Guests have no photos and no consent check yet.
- [ ] Team for 2027: confirm members/roles (skautIS 2027 listing differs: no Frantáre, no
      zástupce, Vitouš = stálý instruktor), consent to publication, better photos (Vilda 169 px,
      Pepe/Jirásek < 500 px), stories for members without one (from the team only).
- [ ] FAQ questions not answered elsewhere on the page (block `faq` is hidden until then).
- [ ] Pořadatel (organising unit) – unknown; `nastaveni.yaml` → `poradatel`.
- [ ] Final logo as SVG; official skaut logo as SVG.
- [ ] Organisation safety: second owner of `corda-cz`, require 2FA.
- [ ] skautIS 2027 listing still links the gallery to the old `@clkcorda` Instagram (fix in skautIS).
- [ ] Editor guide in Czech (`docs/navod-pro-editory.md`), PLAN §14 usability test.
- [ ] Optional later: Instagram feed (build-time, see `research/instagram.md`), Historie page.
