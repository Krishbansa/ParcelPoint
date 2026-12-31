"""Run from the repo root on a feature branch: python v2/apply_v2.py"""
import pathlib, shutil
def edit(path, old, new):
    p = pathlib.Path(path); s = p.read_text(encoding="utf-8")
    assert s.count(old) == 1, f"{path}: expected exactly one match for {old!r}"
    p.write_text(s.replace(old, new), encoding="utf-8", newline="\n")
H, J = "site/index.html", "site/app.js"
edit(H, '<script defer src="app.js">', '<script defer src="occupancy.js"></script><script defer src="app.js">')
edit(H, '<div class="workspace">', '<section class="zones" id="zones" aria-label="Zone occupancy" aria-live="polite"></section>\n<div class="workspace">')
edit(H, '<div id="parcels"', '<p><label><input type="checkbox" id="only"> Awaiting pickup only</label></p><p class="muted" id="count" role="status"></p><div id="parcels"')
edit(J, 'const visible=filterParcels(parcels,el("zone").value,el("search").value);', '''const visible=Occupancy.awaitingOnly(filterParcels(parcels,el("zone").value,el("search").value),el("only").checked);
el("count").textContent="Visible parcels: "+visible.length;
el("zones").replaceChildren(...Occupancy.occupancy(parcels,capacities).map(z=>{const c=make("article","occ "+z.level.toLowerCase()),m=make("meter");m.max=z.capacity;m.value=z.used;m.setAttribute("aria-label",z.zone+" occupancy");c.append(make("h3","",z.zone+": "+z.level),m,make("p","",z.used+" of "+z.capacity+" occupied, "+z.available+" available ("+Math.round(z.percent)+"%)"));return c;}));''')
edit(J, 'el("zone").addEventListener("change",render);', 'el("only").addEventListener("change",render);el("zone").addEventListener("change",render);')
edit(J, 'el("search").value="";el("arrival")', 'el("search").value="";el("only").checked=false;el("arrival")')
with open("site/styles.css", "a", newline="\n") as f:
    f.write("\n.zones{display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:14px;margin:0 0 18px}.occ{background:white;border:2px solid #dddcd5;border-radius:12px;padding:14px}.occ h3,.occ p{margin:4px 0}.occ meter{width:100%}.occ.warning{border-color:#a96f0a;background:#fff6df}.occ.full{border-color:#a12d2d;background:#fdeaea}#only{width:auto}\n")
shutil.copy("v2/site/occupancy.js", "site/occupancy.js")
shutil.copy("v2/tests/occupancy.test.js", "tests/occupancy.test.js")
edit("site/version.json", "1.0.0", "2.0.0")
print("v2 applied")
