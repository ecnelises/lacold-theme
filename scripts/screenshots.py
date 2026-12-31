"""Refresh README specimens from a locally served rake site (optional Playwright)."""
from pathlib import Path
import sys

from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[1]
output = root / "assets/screenshots"
url = sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:8000/"

with sync_playwright() as playwright:
    browser = playwright.chromium.launch(channel="chrome")
    page = browser.new_page(viewport={"width": 1240, "height": 900}, device_scale_factor=2, color_scheme="light")
    page.goto(url + "?view=gallery")
    page.wait_for_selector("#gallery article:nth-child(10)")
    page.evaluate("document.fonts.ready")
    assert page.evaluate("document.fonts.check('italic 16px \"IBM Plex Mono\"')")
    # Use the same renderer, source and type size across every specimen.
    page.add_style_tag(content="""
      #gallery {padding: 12px; gap: 12px; background: #ffffff}
      #gallery .code {font: 16px/1.6 'IBM Plex Mono'; min-height:0; max-height:none; padding:.95em 0}
      #gallery .line {height:1.6em; padding-right:.6em}
      #gallery .line::before {padding:0 1.5ch 0 .8ch;min-width:2.4ch}
      #gallery .bar {height:40px; font: 14px 'IBM Plex Mono'}
      #gallery .tab {height:41px}
      #gallery .frame {box-shadow:none; border-radius:7px}
      #gallery .specimen-name {font-weight:600}
    """)
    gallery = page.locator("#gallery")
    assert gallery.locator(".code").evaluate_all("(els) => els.every(e=>e.scrollWidth<=e.clientWidth && e.scrollHeight<=e.clientHeight)")
    gallery.screenshot(path=output / "presets.png")
    for name, indices in [("pure", [0, 1]), ("paper-sage-dark", [5, 7]), ("rainbow", [8, 9])]:
        gallery.evaluate("(el, keep) => [...el.children].forEach((c,i) => c.hidden=!keep.includes(i))", indices)
        gallery.screenshot(path=output / (name + ".png"))
    browser.close()
