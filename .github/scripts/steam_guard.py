#!/usr/bin/env python3
"""Gera o codigo Steam Guard (5 caracteres) a partir do shared_secret em STEAM_SHARED_SECRET."""
import base64, hashlib, hmac, os, struct, time

secret = base64.b64decode(os.environ["STEAM_SHARED_SECRET"])
digest = hmac.new(secret, struct.pack(">Q", int(time.time()) // 30), hashlib.sha1).digest()
off = digest[-1] & 0xF
n = struct.unpack(">I", digest[off:off + 4])[0] & 0x7FFFFFFF
alphabet = "23456789BCDFGHJKMNPQRTVWXY"
code = ""
for _ in range(5):
    code += alphabet[n % 26]
    n //= 26
print(code)
