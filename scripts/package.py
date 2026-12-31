import hashlib
import json
import os
import pathlib
import re
import zipfile

source = pathlib.Path("site")
output = pathlib.Path("out")
output.mkdir(exist_ok=True)

version_data = json.loads(
    (source / "version.json").read_text(encoding="utf-8")
)

version = version_data["version"]

if not re.fullmatch(r"[A-Za-z0-9.-]+", version):
    raise SystemExit("Invalid application version")

commit = os.environ["GITHUB_SHA"][:7]
run_id = os.environ["GITHUB_RUN_ID"]
attempt = os.environ["GITHUB_RUN_ATTEMPT"]

build = f"{commit}-{run_id}-{attempt}"
release = f"{version}-{build}"

zip_path = output / "parcelpoint.zip"

with zipfile.ZipFile(
    zip_path,
    "w",
    compression=zipfile.ZIP_DEFLATED
) as archive:

    for file in sorted(source.rglob("*")):
        if file.is_file() and file.name != "version.json":
            archive.write(
                file,
                file.relative_to(source).as_posix()
            )

    archive.writestr(
        "version.json",
        json.dumps({
            "version": version,
            "build": build,
            "release": release
        })
    )

digest = hashlib.sha256(
    zip_path.read_bytes()
).hexdigest()

(output / "parcelpoint.zip.sha256").write_text(
    f"{digest}  parcelpoint.zip\n",
    encoding="utf-8"
)

with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as file:
    file.write(f"release={release}\n")
    file.write(f"sha={digest}\n")

print("PACKAGE_OK", release)