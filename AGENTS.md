# AGENTS.md – guide for agents (and humans) working on this repo

Website of **VLK Corda** (vůdcovský lesní kurz, Junák – český skaut), to be served at
`corda.skauting.cz`. Static site: **Hugo** + **Sveltia CMS** (`/admin/`) + **GitHub Actions**
(GitHub Pages preview + automatic FTP upload to Lebeda Hosting; **the site is live** since 2026-12-07).

- Repo: https://github.com/corda-cz/web (public, branch `main`)
- Preview: https://corda-cz.github.io/web/ (not indexed)
- Editor: https://corda-cz.github.io/web/admin/
- Live: https://corda.skauting.cz/ (static files in `/www/` on Lebeda; every push to `main` – including a CMS
  save – is built and uploaded by GitHub Actions in about 3 minutes, with **no review step**)
- Plan and decision history: `PLAN.md` (§0 has the decisions; the rest is the original plan, partly outdated –
  this file wins where they differ)
- **Local-only material (not in the repo):** `research/` (old site extracts, team data, Lebeda notes), `nahledy/`
  (screenshots), `.tools/` (Hugo, Playwright, parked drafts) and the file backup of the old site in
  `~/Projects/corda-zaloha/`. On another machine these are missing – ask the owner instead of guessing.

Read this file fully before editing. Keep it up to date when you change how things work.

---

## 1. Ground rules

1. **Never invent facts.** Dates, prices, conditions, names and roles come from the official
   course listing (kurzy.skaut.cz, event **3672**, see §8) or from the team. If you need a fact
   you don't have, leave a `TODO` and ask. (A made-up "pre-course tasks" step and a team intro
   claiming instructors are graduates were already removed once.)
2. **Each fact has exactly one home on the page** (the owner asked for no duplication):
   - numbers (age, boys only, price, capacity, year) → block `fakta` (data from `rocnik.yaml`)
   - dates of the course parts → block `rocnik` (in the current variant they are drawn inside the red
     sign-up section; the `rocnik` block only supplies the heading and the menu anchor "Termíny")
   - sign-up state and conditions → block `prihlaska` (no countdown in the current variant)
   - e-mail, Instagram, Facebook, photo strip → block `spojeni`
   - footer → logos only
3. **Instructor stories (`pribeh` in `data/tym.yaml`) are verbatim** from the team (2022/2023 site, and
   `Instruktorské medailonky.md` in the repo root for the newer ones). Do not edit, shorten or "fix" them.
   New stories come only from the team. Open question: Pepe, Venda and Rys differ between the two sources
   (see TODOs) – the older text is still used for them.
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
hugo.toml                     site config (the visual variant: params.varianta = cervena)
content/_index.md             homepage = ordered list of blocks (front matter `bloky`)
data/rocnik.yaml              current year: parts, sign-up, conditions, price…
data/tym.yaml                 team (ordered list; `pribeh` = verbatim story)
data/nastaveni.yaml           site settings: name, logos, contacts
assets/css/base.css           all components + design tokens (CSS custom properties)
assets/css/varianty/cervena.css  the one visual variant (tokens + overrides on top of base.css)
assets/media/{foto,tym,logo}  images (processed by Hugo; CMS uploads land here)
layouts/baseof.html           page shell (fonts, CSS, sign-up data attributes)
layouts/home.html             homepage → partial bloky.html
layouts/_partials/bloky.html  renders the block list (see §3)
layouts/_partials/bloky/*.html one template per block type (the defaults)
layouts/_partials/bloky-cervena/*.html  replacements of block templates for the variant
layouts/_partials/*.html      helpers: obr (images), termin/datum-cas (Czech dates),
                              stav-prihlasovani + skript (sign-up state), hlavicka, paticka,
                              tlacitko-prihlasky
static/admin/                 Sveltia CMS: index.html, config.yml, vendored bundle (scripts/vendor-sveltia.sh), skautis-login.*
.github/workflows/web.yml     build + Pages + FTP
scripts/                      install-hugo.sh, nahledy.sh/.py (screenshots)
branding/                     repository social preview (1280x640, upload by hand: Settings > Social preview) and its source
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
`bloky.html` uses `bloky-cervena/<typ>.html` when it exists, otherwise `bloky/<typ>.html`. Use
`templates.Exists "_partials/…"` (not `partials/…`) for such checks in Hugo ≥ 0.146.

### Anchors in the merged Termíny + Přihláška section (variant G)
The section carries the id of the `rocnik` block (`#terminy`, menu "Termíny" lands on its top edge); the sign-up
part inside it (`.prihlasovani`) carries the id of the `prihlaska` block (`#prihlaska`, menu "Přihláška" and the
sign-up button land there). Both ids come from the blocks' `kotva` fields, so keep them in sync with the menu.

### CMS gotcha: empty strings
Sveltia saves optional fields it has no value for as `''` (empty string), not as missing. Templates must therefore
test for non-empty values (`{{ if .menu }}`), never for `nil` – an empty `menu` once produced an empty main-menu
item (a stray gap before "Kontakt"). Same for `role`, `foto`, `zamereni`.

### Anchors and the sticky header
`html { scroll-padding-top: var(--hlavicka-v) }` (base.css) must equal the sticky header height, so a
menu click lands flush under it.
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
  second in the browser and runs the countdown (if a variant renders one; the current one doesn't). Elements with `data-kdyz="<state>"` are shown only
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
- People listed with `skupina: historie` (gen. Blesk, Dominik) are just a record; add a `pribeh`/`foto` and switch the group to show them.
- Members without `foto` get a placeholder with the first letter of the nickname (new guests have no photos yet).
- The grid is flex (`.tym`, column count `--n` per breakpoint), so an incomplete last row of a group is centred.
- `pribeh` is rendered with `markdownify` (so `~~strike~~` and `*italic*` work; a literal asterisk is written `\*`).
- Members with `pribeh` are `<button popovertarget>` cards opening a native `popover` dialog
  (no JS); a small "+" badge on the photo is the only hint. `zamereni` is printed on the card for everyone.

## 4. Visual variant

Only **G `cervena`** is left (chosen 2026-12-07). The other six variants (A les, B ohen, C mozaika, D stezka,
E srdcari, F mysak), the `/varianty/` pages and the preview switcher were removed in the commit "Remove the
other visual variants". They are recoverable from git history (commit `1d36b53` has all of them).

- Palette: ONE red `#a21f16` as the only background colour (facts band with gentle asymmetric waves, sign-up,
  Sursum corda, footer), white elsewhere, beige never; dark red `#732813` only for text; photos on white (the
  Sursum photo on red gets a white frame). Opening: all white, "Vůdcovský lesní kurz" / big CORDA / "Rok 2027 | 30.
  ročník" / 4 photos / claim; the sign-up button sits in the opening next to "Co tě čeká"; the header (main menu) has no button. "Termíny" is merged into the
  sign-up section (the `rocnik` block renders nothing, its heading/anchor feed the section), no countdown. No logo for
  now (`hlavicka.html`: `$logo := false`; the footer shows only the skaut logo).
- Tokens (colours, radii, blob shapes) are CSS custom properties at the top of `base.css`;
  `cervena.css` overrides them and adds layout tweaks. Team photo shape per card is `--tvar`.
- The block markup that differs from the defaults lives in `layouts/_partials/bloky-cervena/` (`uvod`, `fakta`,
  `rocnik`, `prihlaska`, `spojeni`, `text_foto` – see §3, "Variant-specific block markup").
- Non-production builds (`hugo server`, GitHub Pages preview) get `noindex`; there is no switcher any more.

## 5. Build, preview, screenshots

```sh
scripts/install-hugo.sh          # pinned Hugo extended (v0.171.0) → .tools/hugo
.tools/hugo server               # http://localhost:1313/ (development env)
.tools/hugo --gc --minify        # production build → public/
scripts/nahledy.sh               # build + desktop/mobile screenshots → nahledy/
```

Environments: `production` (corda.skauting.cz, indexed), `nahled` (Pages preview, baseURL
`/web/`, noindex), `development` (`hugo server`, noindex). Anything not `production`
gets `noindex`.

Hugo notes: use `hugo.Data` (not `site.Data`, removed in v0.156); per-format image quality is in
`[imaging.webp]`. Always test the preview base path:
`.tools/hugo --environment nahled --baseURL https://corda-cz.github.io/web/ --destination <dir>`
and check that no root-relative URL lacks `/web/`.

Screenshots need Playwright in `.tools/venv` and Chromium in `.tools/pw` (see README); in a
minimal container the missing system libraries are extracted to `.tools/sysroot`.

## 6. CMS (Sveltia)

- `static/admin/index.html` loads the **vendored** `static/admin/sveltia-cms.js` (+ `chunks/`, 3.3 MB, from
  `scripts/vendor-sveltia.sh`: pinned version, sha512-checked, no source maps). The admin page holds a GitHub write
  token once someone is signed in, so it must not run a script from a CDN. Two small cosmetic files from the bridge
  repository sit next to it: `skautis-login.css`/`.js` (one skautIS button, no password form, hidden panels the login
  service does not provide; see the bridge's `docs/admin-ui.md`). They are copies: update them from the bridge repo.
  **Not everything is vendored:** Sveltia lazy-loads some JavaScript modules from unpkg at runtime, with exact
  versions in the URL (observed 2026-12-08: `@sindresorhus/transliterate`, because `slug.clean_accents` is on; the
  WebP/image encoders on upload, `dayjs` locales, `immutable`, …), plus locale files and fonts from unpkg/jsDelivr.
  Those scripts run on the admin page and could read the GitHub token, so a compromise of npm/unpkg is still a
  (low-probability) path to write access. Accepted for now; the real mitigation is the ruleset and the trust in editors (below). A
  stricter option would be a `Content-Security-Policy` that allows scripts only from `'self'` and `unpkg.com`.
- `static/admin/config.yml`: backend `github`, repo `corda-cz/web`, branch `main`, `auth_type: additions`,
  `base_url: https://corda.skauting.cz/auth`; singletons
  ordered by task (Ročník a přihlašování, Tým, Úvodní stránka, Nastavení webu); Czech labels and
  hints; uploads go to `assets/media/…`, resized in the browser to WebP ≤ 2400 px.
- UI language follows the browser (Czech browser → Czech UI); it can't be forced in config.
- **Keep config.yml in sync with templates and data.** After changing it, load `/admin/` in a
  headless browser and check the console for configuration warnings (an unquoted `:` inside a
  hint once broke the YAML). Snippet: see `scripts/nahledy.py` for the server setup, then
  `page.goto(".../admin/index.html")` and collect `console` messages of type warning/error.
- **Login: skautIS, through the bridge.** Editors click **Přihlásit se přes skautIS**; no GitHub account is needed.
  The bridge is a separate repository, **`skautis-sveltia-bridge`** (https://github.com/corda-cz/skautis-sveltia-bridge,
  PHP, deployed by hand to `/www/auth/` on Lebeda; the Hugo deploy never touches that folder). It speaks the
  sign-in part of Sveltia's *Additions* protocol (`auth_type: additions`), so Sveltia is unmodified. After a skautIS
  login it hands the CMS a **GitHub App installation token** (repository `corda-cz/web` only, *Contents* permission only), and the CMS then reads and
  saves to GitHub directly. Each commit is made by the app and credits the person with `Co-authored-by`.
- **Who may edit** is an allowlist of skautIS person IDs (`editors` in the bridge's `config.php` on the server, with a
  role `editor` or `viewer`), not a list in this repository. To add someone: have them try to sign in once; the page
  they get shows their skautIS ID; add it to `config.php` and upload the file. Read the bridge's `docs/` before changing
  anything there (`docs/deployment.md`, `docs/first-production-login.md`, `docs/security.md`).
- **Consequences to know:** an editor's browser holds a token that can write to the **whole** repository for up to an
  hour; the bridge cannot restrict paths. `main` is protected against force-push/deletion by the ruleset `protect-main`
  (only repository admins bypass it; the app does not). **Path rulesets for `.github/**`, `static/admin/**`, `layouts/**`
  are impossible on a public repo on the free plan** (GitHub: "Source public repos cannot have push rules"); the app has
  no *Workflows* permission, so `.github/workflows/**` is safe, but `layouts/**` and `static/admin/**` are not: editors are
  trusted like committers (bridge `docs/deployment.md` step 2 lists options, e.g. a deploy gate). Every save still goes live in
  ~3 minutes with no review. There are no entry locks (hidden warning) and no comments (hidden panel).
- **How skautIS returns the login (found 2026-12-08, official help "Přihlašovací stránka"):** skautIS POSTs the token to
  the **URL registered for the App ID**, not to the `ReturnUrl` of the login link, and blocks the App ID on any other
  URL. The old WordPress plugin's help has people register the **site root** (`https://corda.skauting.cz/`, with the
  slash) for all three URLs, so that is very likely what is registered, and nothing has to be asked from skautIS. The
  site root is static (Hugo), so one rewrite rule in `/www/.htaccess` (`deploy/root.htaccess` in the bridge repo,
  deployment.md step 4b) hands a **POST to the bare root** to the bridge. **`/www/.htaccess` may already exist**: read and
  merge, never replace; a bad rule is a site-wide 500 (delete the rule over FTP). Later it could live in `static/.htaccess`
  here, but not before it is proven on the server.
- **Live since 2026-12-08:** `/admin/` signs in with skautIS through the bridge (repo `corda-cz/skautis-sveltia-bridge`,
  running in `/www/auth/` on Lebeda; its `docs/recovery.md` says what to do when something fails). Verified end to end:
  real login, a real save by the GitHub App (commit `0b6f174`, verified, `Co-authored-by` the person) and the deploy.
  Editors are the skautIS person IDs in `editors` of the **server's** `/www/auth/app/config/config.php` (not in this repo;
  to add one: the person signs in once, sends the ID shown on the refusal page, the maintainer adds it). Saves are commits
  by the app `corda-skautis-bridge[bot]`; editors can change any file except `.github/workflows` (no path rules possible on
  a public free-plan repo). Do not merge changes to `static/admin/` without a way back: reverting restores the token login.
- **The GitHub Pages preview editor** (`https://corda-cz.github.io/web/admin/`) no longer signs in: the bridge only
  accepts the `corda.skauting.cz` origin. Use the live `/admin/`.
- **Token fallback:** delete the `auth_type`/`base_url` lines of `config.yml` (and the two `skautis-login.*` lines of
  `index.html` are harmless) to get the personal-access-token login back; create the token as before (fine-grained,
  resource owner **`corda-cz`**, only repository `web`, permission **Contents: Read and write**, short expiry,
  revoke afterwards). Never put a token in the repo or in chat.
- **Alternative that needs no code of ours:** *Sveltia CMS Additions* (Cloudflare Worker, username/password, no skautIS)
  if the bridge ever has to be dropped.
- The CMS is pinned to 5.3.0 (5.6.7 existed on 2026-12-08; not upgraded). **To upgrade:** change the version in the
  bridge repository's `tests/e2e/run.py`, run its browser test, then change `scripts/vendor-sveltia.sh` here, run it, commit.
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

State on 2026-12-05 (historical):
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
  build is in `/www/` (`index.html`, `css/`, `media/`, `admin/`, `sitemap.xml`); `/www/novy/` is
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
- Unknown state: a write of `/www/.htaccess` (HTTPS redirect draft, `.tools/pending/htaccess-https-redirect.txt`) hung
  while the laptop was blocked. Check whether `/www/.htaccess` exists and what it contains before adding another
  one; test any redirect rule on a phone, because a wrong rule makes a redirect loop. The deploy never touches it.
- Deploy debugging recipe: `gh run list --repo corda-cz/web`, `gh run view <id> --log` (the `ftp` job log lists every
  Create/Upload/Replace/Delete). Deleting files from the repo deletes them on the server too (verified 2026-12-07,
  91 files), but only files the action itself uploaded.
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
- The GitHub MCP server is also authorised (user `lachmanfrantisek`, admin of org `corda-cz`); its session expires –
  `gh` (unsandboxed) is the reliable alternative.
- Headless Chromium for screenshots/checks: run with `LD_LIBRARY_PATH=$PWD/.tools/sysroot/usr/lib64
  PLAYWRIGHT_BROWSERS_PATH=$PWD/.tools/pw .tools/venv/bin/python …`. The page loads fonts from `cdn.skauting.cz`;
  when that host is unreachable (e.g. the IP ban in §7) `page.goto` times out – abort those requests with
  `page.route("**/cdn.skauting.cz/**", lambda r: r.abort())`. The image viewer caches by file name: use a new name.
- FTP via the GVFS mount works for small manual fixes, but a stuck write leaves processes in state `D`
  (kill `gvfsd-ftp`). Prefer the CI upload; never ask for or handle the FTP password.

## 10. Open TODOs

- [x] Visual variant chosen (G Červená); the others removed (§4).
- [x] FTP access to Lebeda, file backup, test deploy to `/www/novy/` (2026-12-05).
- [x] Cutover to `/www`, WordPress moved to `/www/wordpress-old/` (2026-12-07); CI secrets set (environment `github-pages`).
- [ ] Database backup (optional, Lebeda admin → Zálohy; only needed to revive WordPress), HTTPS redirect, delete `/www/novy/`.
- [x] CI → FTP upload works (sync-state seed, 2026-12-07); `DEPLOY_ENABLED` is `true`.
- [x] CMS login for people without GitHub accounts: live 2026-12-08 (see §6). Open: add the other editors' skautIS IDs; watch a session refresh after the first hour.
- [x] Vendor Sveltia into `static/admin/` (`scripts/vendor-sveltia.sh`, branch `skautis-login`).
- [ ] Medailonky: `Instruktorské medailonky.md` (repo root, from the team) is the source of the guest stories. Pepe, Venda, Rys
      differ there from the 2022/2023 texts in `tym.yaml` – not applied yet, ask which version is current. `gen. Blesk` and `Dominik`
      have no text there (kept as `skupina: historie`). Guest portraits are from the old media library; no consent check.
- [ ] Team for 2027: confirm members/roles (skautIS 2027 listing differs: no Frantáre, no
      zástupce, Vitouš = stálý instruktor), consent to publication, better photos (Vilda 169 px,
      Pepe/Jirásek < 500 px), stories for members without one (from the team only).
- [ ] FAQ questions not answered elsewhere on the page (block `faq` is hidden until then).
- [ ] Pořadatel (organising unit) – unknown; `nastaveni.yaml` → `poradatel`.
- [ ] Final logo as SVG; official skaut logo as SVG.
- [ ] Organisation safety: second owner of `corda-cz`, require 2FA.
- [ ] skautIS 2027 listing still links the gallery to the old `@clkcorda` Instagram (fix in skautIS).
- [ ] Editor guide in Czech (`docs/navod-pro-editory.md`), PLAN §14 usability test.
- [ ] Test the CMS end to end after the skautIS login is live (login, move a person between groups, upload a photo) and watch the deploy.
- [ ] Optional later: Instagram feed (build-time, see `research/instagram.md`), Historie page.
