# VLK Corda – web

Static website for VLK Corda (corda.skauting.cz), built with [Hugo](https://gohugo.io/).
See `PLAN.md` for the overall plan.

## Run locally

```sh
scripts/install-hugo.sh        # downloads the pinned Hugo into .tools/
.tools/hugo server             # http://localhost:1313/
```

Visual variants for comparison: http://localhost:1313/varianty/
(switch between them with the bar at the bottom of the page).

## Try the editor (CMS) locally

The editor is [Sveltia CMS](https://sveltiacms.app/) at `/admin/` (config: `static/admin/config.yml`).
Before the site is on GitHub, it can edit the local files directly:

1. Once: `git init` in the project folder (the CMS checks that a `.git` folder exists).
2. `.tools/hugo server`
3. In Chrome/Edge/Brave (not Firefox/Safari) open http://localhost:1313/admin/index.html
4. Click **Pracovat s lokálním repozitářem** and select the project folder.
5. Edit and save; the files change on disk and `hugo server` reloads the site at http://localhost:1313/.

**Flatpak browsers (e.g. Chromium on Fedora Silverblue)** refuse the folder with "contains system
files": the file picker hands the page a `/run/user/…/doc/…` path and Chromium blocks everything
under `/run`. Give the browser direct access to the project so the real path is used, then restart it:

```sh
flatpak override --user --filesystem=~/Projects/corda org.chromium.Chromium
```

(or add the folder in Flatseal → Chromium → Filesystem). Alternatively use a non-Flatpak Chromium,
e.g. installed inside a toolbox.

## Where things are

| What | Where |
|---|---|
| Homepage blocks (texts, order, photos) | `content/_index.md` |
| Current year, dates, sign-up | `data/rocnik.yaml` |
| Team | `data/tym.yaml` |
| Site settings, contacts | `data/nastaveni.yaml` |
| Photos and logos | `assets/media/` (resized to WebP at build time) |
| Templates | `layouts/` (one partial per block in `layouts/_partials/bloky/`) |
| Styles | `assets/css/base.css` + `assets/css/varianty/<varianta>.css` |

The sign-up state (`před / otevřeno / naplněno / uzavřeno`) is computed from
`data/rocnik.yaml` at build time and again in the browser, so the buttons switch
exactly when sign-up opens.

## Screenshots of the variants (optional)

`scripts/nahledy.sh` builds the site and saves desktop and mobile screenshots to
`nahledy/`. It needs Playwright in `.tools/venv` and Chromium in `.tools/pw`:

```sh
python3 -m venv .tools/venv && .tools/venv/bin/pip install playwright
PLAYWRIGHT_BROWSERS_PATH=$PWD/.tools/pw .tools/venv/bin/python -m playwright install chromium-headless-shell
```

In a minimal container, missing system libraries can be extracted into
`.tools/sysroot` with `dnf download` + `rpm2cpio` (the script adds it to `LD_LIBRARY_PATH`).
