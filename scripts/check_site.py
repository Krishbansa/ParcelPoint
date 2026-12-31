import json, pathlib, re, sys
s = pathlib.Path("site")
for f in s.glob("*.json"): json.loads(f.read_text())
html = (s/"index.html").read_text()
missing = [r for r in re.findall(r'(?:src|href)="([^"#:]+)"', html) if not (s/r).is_file()]
css = (s/"styles.css").read_text()
ids = re.findall(r'\sid="([^"]+)"', html)
if missing or css.count("{") != css.count("}") or len(ids) != len(set(ids)) or "<!doctype html>" not in html.lower():
    sys.exit(f"site check failed: missing={missing}")
