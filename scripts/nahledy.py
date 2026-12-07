#!/usr/bin/env python3
"""Render screenshots of the visual variants from the built site in ./public.

Usage: scripts/nahledy.sh   (builds the site first, then runs this script)
Output: nahledy/<varianta>-{desktop,mobil}[-cela].png
"""
import functools
import http.server
import pathlib
import threading

from playwright.sync_api import sync_playwright

ROOT = pathlib.Path(__file__).resolve().parent.parent
PUBLIC = ROOT / "public"
OUT = ROOT / "nahledy"
VARIANTY = ["les", "ohen", "mozaika", "stezka", "srdcari", "mysak", "cervena"]
VIEWPORTS = {"desktop": (1440, 900), "mobil": (390, 844)}
HIDE = ".prepinac { display: none !important; }"


class TichyHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args) -> None:
        pass


SCROLL = """async () => {
  for (let y = 0; y < document.body.scrollHeight; y += 400) {
    window.scrollTo({ top: y, behavior: "instant" });
    await new Promise(r => setTimeout(r, 80));
  }
  window.scrollTo({ top: 0, behavior: "instant" });
}"""


def main() -> None:
    OUT.mkdir(exist_ok=True)
    handler = functools.partial(TichyHandler, directory=PUBLIC)
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    base = f"http://127.0.0.1:{server.server_port}"

    with sync_playwright() as p:
        browser = p.chromium.launch()
        for nazev, (w, h) in VIEWPORTS.items():
            page = browser.new_page(viewport={"width": w, "height": h}, device_scale_factor=1)
            for v in VARIANTY:
                page.goto(f"{base}/varianty/{v}/", wait_until="networkidle")
                page.add_style_tag(content=HIDE)
                page.evaluate(SCROLL)
                page.wait_for_load_state("networkidle")
                page.evaluate("document.fonts.ready")
                page.wait_for_timeout(300)
                page.screenshot(path=OUT / f"{v}-{nazev}.png")
                page.screenshot(path=OUT / f"{v}-{nazev}-cela.png", full_page=True)
                sirka = page.evaluate("document.documentElement.scrollWidth")
                varovani = f"  ! horizontal overflow: {sirka}px > {w}px" if sirka > w else ""
                print("ok", v, nazev, varovani)
            page.close()
        browser.close()
    server.shutdown()


if __name__ == "__main__":
    main()
