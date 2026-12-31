import hashlib, json, os, pathlib, zipfile
src, out = pathlib.Path("site"), pathlib.Path("out"); out.mkdir(exist_ok=True)
version = json.loads((src/"version.json").read_text())["version"]
build = f'{os.environ["GITHUB_SHA"][:7]}-{os.environ["GITHUB_RUN_ID"]}-{os.environ["GITHUB_RUN_ATTEMPT"]}'
release = f"{version}-{build}"
with zipfile.ZipFile(out/"parcelpoint.zip", "w", zipfile.ZIP_DEFLATED) as z:
    for f in sorted(src.rglob("*")):
        if f.is_file() and f.name != "version.json":
            z.write(f, f.relative_to(src).as_posix())
    z.writestr("version.json", json.dumps({"version": version, "build": build, "release": release}))
digest = hashlib.sha256((out/"parcelpoint.zip").read_bytes()).hexdigest()
(out/"parcelpoint.zip.sha256").write_text(f"{digest}  parcelpoint.zip\n")
with open(os.environ["GITHUB_OUTPUT"], "a") as f:
    f.write(f"release={release}\nsha={digest}\n")
