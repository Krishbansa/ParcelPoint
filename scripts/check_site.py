import json
import pathlib
import re
import sys

site = pathlib.Path("site")

required = [
    "index.html",
    "app.js",
    "parcels.js",
    "styles.css",
    "health.json",
    "version.json",
]

missing = [
    name for name in required
    if not (site / name).is_file()
]

if missing:
    sys.exit(f"Missing application files: {missing}")

for file in site.glob("*.json"):
    json.loads(file.read_text(encoding="utf-8"))

html = (site / "index.html").read_text(encoding="utf-8")

references = re.findall(
    r'(?:src|href)="([^"#:?]+)(?:\?[^"]*)?"',
    html
)

missing_assets = [
    ref for ref in references
    if not (
        ref.startswith(("http://", "https://", "//", "/"))
        or (site / ref).is_file()
    )
]

if missing_assets:
    sys.exit(f"Missing assets: {missing_assets}")

ids = re.findall(r'\sid="([^"]+)"', html)

if len(ids) != len(set(ids)):
    sys.exit("Duplicate HTML IDs detected")

if "<!doctype html>" not in html.lower():
    sys.exit("HTML doctype missing")

print("SITE_VALIDATION_OK")