#!/usr/bin/env python3
"""Extrai um GMA (ou .bin LZMA do steamcmd) para uma pasta, sem dependencias externas.
Uso: extract_gma.py <arquivo> <pasta_destino> <manifest.json>"""
import hashlib, json, lzma, struct, sys
from pathlib import Path, PurePosixPath

MAX_FILE = 95 * 1024 * 1024  # limite de push do GitHub e 100 MB


def read_cstr(f):
    out = bytearray()
    while True:
        b = f.read(1)
        if not b or b == b"\0":
            return out.decode("utf-8", "replace")
        out += b


def open_gma(path):
    raw = open(path, "rb")
    if raw.read(4) == b"GMAD":
        raw.seek(0)
        return raw
    raw.close()
    # .bin do steamcmd = GMA comprimido em LZMA; descomprime para disco
    tmp = Path(str(path) + ".gma")
    dec = lzma.LZMADecompressor(format=lzma.FORMAT_AUTO)
    with open(path, "rb") as src, open(tmp, "wb") as dst:
        while True:
            chunk = src.read(1 << 20)
            if not chunk:
                break
            dst.write(dec.decompress(chunk))
    f = open(tmp, "rb")
    assert f.read(4) == b"GMAD", "arquivo nao e um GMA valido"
    f.seek(0)
    return f


def main(src, dest, manifest):
    dest = Path(dest).resolve()
    dest.mkdir(parents=True, exist_ok=True)
    f = open_gma(src)
    f.read(4)
    version = f.read(1)[0]
    f.read(8 + 8)  # steamid, timestamp
    if version > 1:
        while read_cstr(f):
            pass
    title, desc, author = read_cstr(f), read_cstr(f), read_cstr(f)
    f.read(4)
    entries = []
    while True:
        num = struct.unpack("<I", f.read(4))[0]
        if num == 0:
            break
        name = read_cstr(f)
        size = struct.unpack("<q", f.read(8))[0]
        f.read(4)
        entries.append((name, size))
    files, skipped, addon_json = [], [], None
    for name, size in entries:
        data = f.read(size)
        assert len(data) == size, f"GMA truncado em {name}"
        rel = PurePosixPath(name.replace("\\", "/"))
        assert not rel.is_absolute() and ".." not in rel.parts, f"caminho inseguro: {name}"
        if rel.as_posix().lower() == "addon.json":
            addon_json = data.decode("utf-8", "replace")
            continue
        if size > MAX_FILE:
            skipped.append({"path": rel.as_posix(), "size": size, "reason": "acima de 95 MB"})
            continue
        out = dest / rel
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_bytes(data)
        files.append({"path": rel.as_posix(), "size": size, "sha256": hashlib.sha256(data).hexdigest()})
    Path(manifest).write_text(json.dumps({
        "gma_title": title, "gma_description": desc, "gma_author": author, "gma_version": version,
        "addon_json": addon_json,
        "files": sorted(files, key=lambda x: x["path"]), "skipped": skipped,
    }, ensure_ascii=False, indent=1))
    print(f"{src}: {len(files)} arquivos, {len(skipped)} ignorados, titulo={title!r}")


if __name__ == "__main__":
    main(*sys.argv[1:4])
