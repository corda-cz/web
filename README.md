# VLK Corda – web

Website of VLK Corda (corda.skauting.cz): [Hugo](https://gohugo.io/) static site,
[Sveltia CMS](https://sveltiacms.app/) editor at `/admin/`, built and deployed by GitHub Actions.

- Live: https://corda.skauting.cz/ · Preview: https://corda-cz.github.io/web/ (not indexed)
- Editor: https://corda-cz.github.io/web/admin/
- **Working on the code (people or AI agents): read [`AGENTS.md`](AGENTS.md) first.**
- Plan and decisions: [`PLAN.md`](PLAN.md)

## Editing content

Open the editor, choose **Přihlásit se pomocí přístupového tokenu** (not the GitHub button – it ends with
"Not Found") and paste a GitHub fine-grained token: resource owner **`corda-cz`**, repository `web`, permission
*Contents: Read and write*, created at https://github.com/settings/personal-access-tokens/new. Each save is a
commit to `main`; **the live site updates in about 3 minutes, without review**, and edits are credited to the
token's owner. Details and options for people without GitHub accounts: `AGENTS.md` §6.

| What | Where in the editor | File |
|---|---|---|
| Dates, sign-up, price, conditions | Ročník a přihlašování | `data/rocnik.yaml` |
| Team | Tým | `data/tym.yaml` |
| Homepage blocks (texts, order, photos) | Úvodní stránka | `content/_index.md` |
| Name, logos, contacts | Nastavení webu | `data/nastaveni.yaml` |

If two people edit the same section at once, the editor warns the second one before saving.

## Run locally

```sh
scripts/install-hugo.sh        # downloads the pinned Hugo into .tools/
.tools/hugo server             # http://localhost:1313/
```


### Editor against local files

1. `.tools/hugo server`
2. In Chrome/Edge/Brave (not Firefox/Safari) open http://localhost:1313/admin/index.html
3. Click **Pracovat s lokálním repozitářem** and select the project folder.

**Flatpak browsers (e.g. Chromium on Fedora Silverblue)** refuse the folder with "contains system
files": the file picker hands the page a `/run/user/…/doc/…` path and Chromium blocks everything
under `/run`. Give the browser direct access to the project and restart it:

```sh
flatpak override --user --filesystem=~/Projects/corda org.chromium.Chromium
```

(or Flatseal → Chromium → Filesystem), or use a non-Flatpak Chromium, e.g. inside a toolbox.

## Deployment

`.github/workflows/web.yml`: every push builds the site; `main` publishes the GitHub Pages preview and uploads
the production build to Lebeda over FTPS (`/www/`). Secrets live in the GitHub environment `github-pages`, the
switches in repo variables (`DEPLOY_ENABLED`, `FTP_DIR`). Details, known pitfalls and the cutover state:
`AGENTS.md` §7.

## Screenshots (optional)

`scripts/nahledy.sh` builds the site and saves desktop and mobile screenshots of the homepage to
`nahledy/`. Needs Playwright in `.tools/venv` and Chromium in `.tools/pw`:

```sh
python3 -m venv .tools/venv && .tools/venv/bin/pip install playwright
PLAYWRIGHT_BROWSERS_PATH=$PWD/.tools/pw .tools/venv/bin/python -m playwright install chromium-headless-shell
```

In a minimal container, missing system libraries can be extracted into `.tools/sysroot` with
`dnf download` + `rpm2cpio` (the script adds it to `LD_LIBRARY_PATH`).
