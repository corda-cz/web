#!/usr/bin/env python3
"""Renders an SVG/HTML file to PNG with headless Chromium (Playwright).

  python3 branding/render.py <input.svg|html> <output.png> <width> <height>

Used for the GitHub App logo and the repository social-preview images (docs/branding.md).
"""
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright

src, out, w, h = Path(sys.argv[1]).resolve(), sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
with sync_playwright() as p:
    browser = p.chromium.launch()
    page = browser.new_page(viewport={"width": w, "height": h})
    page.goto(src.as_uri())
    page.screenshot(path=out, omit_background=False)
    browser.close()
