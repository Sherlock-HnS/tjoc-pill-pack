#!/usr/bin/env python3
"""Compara import/<nome>/manifest.json e lista arquivos repetidos entre pacotes (e com o addon/ atual)."""
import json, sys
from pathlib import Path

root = Path("import")
packs = {p.parent.name: {f["path"].lower(): f for f in json.loads(p.read_text())["files"]}
         for p in sorted(root.glob("*/manifest.json"))}
current = {}
if Path("addon").is_dir():
    import hashlib
    for f in Path("addon").rglob("*"):
        if f.is_file():
            current[f.relative_to("addon").as_posix().lower()] = hashlib.sha256(f.read_bytes()).hexdigest()
lines = ["# Relatorio de importacao", ""]
for name, files in packs.items():
    total = sum(f["size"] for f in files.values())
    lua = sum(1 for p in files if p.endswith(".lua"))
    lines.append(f"- **{name}**: {len(files)} arquivos ({total/1e6:.1f} MB), {lua} Lua")
lines += ["", "## Arquivos presentes em mais de um pacote", ""]
seen, any_conflict = {}, False
for name, files in packs.items():
    for path, f in files.items():
        seen.setdefault(path, []).append((name, f["sha256"]))
for path, owners in sorted(seen.items()):
    if len(owners) > 1:
        same = len({h for _, h in owners}) == 1
        any_conflict = any_conflict or not same
        lines.append(f"- `{path}`: {', '.join(n for n, _ in owners)} - {'identico' if same else '**DIFERENTE**'}")
lines += ["", "## Arquivos que ja existem no addon/ atual (TJOC)", ""]
for name, files in packs.items():
    for path, f in files.items():
        if path in current:
            lines.append(f"- `{path}` ({name}): {'identico' if current[path] == f['sha256'] else '**DIFERENTE**'}")
for name in packs:
    m = json.loads((root / name / "manifest.json").read_text())
    for s in m["skipped"]:
        lines.append(f"- IGNORADO {name}: `{s['path']}` {s['size']/1e6:.0f} MB ({s['reason']})")
    lines.append(f"- addon.json de {name}: `{(m['addon_json'] or '').replace(chr(10), ' ')[:300]}`")
Path("import/REPORT.md").write_text("\n".join(lines) + "\n")
print("\n".join(lines))
