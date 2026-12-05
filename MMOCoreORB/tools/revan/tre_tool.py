#!/usr/bin/env python3
"""Reader and writer for the 0005TREE format used by the Ghosts client TREs.

Layout (little endian):
  char[8]  "EERT5000"
  u32      fileCount
  u32      metadataOffset
  u32      compression (2 = zlib)
  u32      compressedRecordSize
  u32      2
  u32      compressedNameSize
  u32      rawNameSize
  ...      fileCount zlib streams (file data)
  ...      zlib record table: fileCount * 24 bytes
  ...      zlib name table: rawNameSize bytes of NUL-terminated paths
  ...      fileCount * 16 bytes: MD5 of each file's uncompressed data, record order

Record (24 bytes): 0, rawSize, dataOffset, compression, compressedSize, nameOffset
"""
import hashlib
import struct
import zlib

MAGIC = b"EERT5000"


def split_streams(data):
    out = []
    off = 0
    while off < len(data):
        d = zlib.decompressobj()
        try:
            part = d.decompress(data[off:])
        except zlib.error:
            break
        if not d.eof:
            break
        used = len(data) - off - len(d.unused_data)
        out.append((part, used))
        off += used
    return out


def read(path):
    data = open(path, "rb").read()
    if data[:8] != MAGIC:
        raise ValueError("not a 0005TREE file: %r" % data[:8])
    count, meta, comp, rec_size, _, name_size, name_raw = struct.unpack("<7I", data[8:36])
    tail = split_streams(data[meta:])
    record_blob = tail[0][0] if tail else b""
    names = tail[1][0] if len(tail) > 1 else b""
    records = []
    for i in range(0, len(record_blob), 24):
        rec = record_blob[i:i + 24]
        if len(rec) == 24:
            records.append(struct.unpack("<6I", rec))
    name_list = [n.decode("latin1") for n in names.split(b"\0") if n]
    files = {}
    for rec, name in zip(records, name_list):
        _, raw_size, offset, compression, compressed_size, _ = rec
        blob = data[offset:offset + compressed_size]
        files[name] = blob if compression == 0 else zlib.decompressobj().decompress(blob)
    return {
        "count": count,
        "files": files,
        "records": records,
        "names": name_list,
        "raw": data,
    }


def build(names_and_data):
    """names_and_data: list of (path, bytes) in order."""
    blobs = [zlib.compress(data, 9) for _, data in names_and_data]
    header_len = 36
    offsets = []
    pos = header_len
    for blob in blobs:
        offsets.append(pos)
        pos += len(blob)
    meta = pos
    names = bytearray()
    name_offsets = []
    for path, _ in names_and_data:
        name_offsets.append(len(names))
        names += path.encode("latin1") + b"\0"
    records = b""
    for (path, data), blob, offset, name_offset in zip(names_and_data, blobs, offsets, name_offsets):
        records += struct.pack("<6I", 0, len(data), offset, 2, len(blob), name_offset)
    rec_blob = zlib.compress(records, 9)
    name_blob = zlib.compress(bytes(names), 9)
    md5s = b"".join(hashlib.md5(data).digest() for _, data in names_and_data)
    header = MAGIC + struct.pack(
        "<7I", len(names_and_data), meta, 2, len(rec_blob), 2, len(name_blob), len(names)
    )
    return header + b"".join(blobs) + rec_blob + name_blob + md5s


if __name__ == "__main__":
    import sys
    for path in sys.argv[1:]:
        try:
            t = read(path)
        except Exception as exc:
            print(path, "ERROR", exc)
            continue
        print("===", path, "count", t["count"], "files", len(t["files"]))
        for name in t["names"][:40]:
            print("   ", name, len(t["files"].get(name, b"")))
