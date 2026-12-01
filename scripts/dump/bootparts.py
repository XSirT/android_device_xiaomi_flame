#!/usr/bin/env python3
"""Decode kernel and device-tree pieces from an unpacked dump:
- split concatenated DTBs (vendor_boot dtb) and every overlay in dtbo.img, then decompile to .dts
- pull the kernel config (IKCONFIG) and version string out of the kernel image
Usage: bootparts.py <dump dir>
"""
import gzip
import os
import re
import struct
import subprocess
import sys

D = sys.argv[1]
OUT = os.path.join(D, "_info", "dt")
os.makedirs(OUT, exist_ok=True)
FDT_MAGIC = b"\xd0\x0d\xfe\xed"


def dtc(path):
    dts = path[:-4] + ".dts"
    r = subprocess.run(["dtc", "-q", "-I", "dtb", "-O", "dts", "-o", dts, path], capture_output=True)
    return r.returncode == 0


def split_fdts(blob, prefix):
    n, i = 0, blob.find(FDT_MAGIC)
    while i >= 0:
        size = struct.unpack(">I", blob[i + 4:i + 8])[0]
        if 0 < size <= len(blob) - i:
            p = f"{prefix}_{n:02d}.dtb"
            with open(p, "wb") as f:
                f.write(blob[i:i + size])
            dtc(p)
            n += 1
            i = blob.find(FDT_MAGIC, i + size)
        else:
            i = blob.find(FDT_MAGIC, i + 4)
    return n


# 1) dtb inside vendor_boot / boot
for img in ("vendor_boot", "boot", "vendor_kernel_boot"):
    p = os.path.join(D, "bootimg", img, "dtb")
    if os.path.isfile(p):
        with open(p, "rb") as f:
            print(img, "dtb:", split_fdts(f.read(), os.path.join(OUT, f"{img}_dtb")), "trees")

# 2) dtbo.img (Android DT table, big-endian header)
p = os.path.join(D, "dtbo.img")
if os.path.isfile(p):
    with open(p, "rb") as f:
        b = f.read()
    if b[:4] == b"\xd7\xb7\xab\x1e":
        _, total, hsize, esize, count, eoff, page, ver = struct.unpack(">8I", b[:32])
        for k in range(count):
            dt_size, dt_off, dt_id, dt_rev = struct.unpack(">4I", b[eoff + k * esize: eoff + k * esize + 16])
            q = os.path.join(OUT, f"dtbo_{k:02d}_id{dt_id:x}_rev{dt_rev:x}.dtb")
            with open(q, "wb") as f:
                f.write(b[dt_off:dt_off + dt_size])
            dtc(q)
        print("dtbo overlays:", count)
    else:
        print("dtbo: no DT table header, scanning:", split_fdts(b, os.path.join(OUT, "dtbo")))

# 3) kernel config + version
for img in ("boot", "vendor_kernel_boot"):
    k = os.path.join(D, "bootimg", img, "kernel")
    if not os.path.isfile(k):
        continue
    with open(k, "rb") as f:
        data = f.read()
    if data[:2] == b"\x1f\x8b":
        data = gzip.decompress(data)
    elif data[:4] in (b"\x02\x21\x4c\x18", b"\x04\x22\x4d\x18"):
        r = subprocess.run(["lz4", "-dc", k], capture_output=True)
        data = r.stdout or data
    with open(os.path.join(D, "_info", f"{img}-kernel-Image"), "wb") as f:
        f.write(data)
    m = re.search(rb"Linux version [^\x00\n]+", data)
    if m:
        with open(os.path.join(D, "_info", "kernel-version.txt"), "w") as f:
            f.write(m.group(0).decode(errors="replace") + "\n")
        print(m.group(0).decode(errors="replace"))
    i = data.find(b"IKCFG_ST")
    if i >= 0:
        try:
            cfg = gzip.decompress(data[i + 8:data.find(b"IKCFG_ED", i)])
            with open(os.path.join(D, "_info", "kernel.config"), "wb") as f:
                f.write(cfg)
            print("kernel config:", cfg.count(b"\n"), "lines")
        except Exception as e:  # noqa: BLE001
            print("ikconfig decode failed:", e)
    else:
        print("kernel has no embedded config (CONFIG_IKCONFIG off)")
