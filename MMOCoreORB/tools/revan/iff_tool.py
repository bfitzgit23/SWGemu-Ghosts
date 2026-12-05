#!/usr/bin/env python3
"""Minimal SWG IFF reader/writer.

Chunks: 4-byte id, big-endian uint32 size, `size` bytes of data, padded to even.
FORM chunks hold a 4-byte form type followed by child chunks.
"""
import struct
import sys


class Chunk(object):
    def __init__(self, cid, data, form_type=None, children=None):
        self.id = cid
        self.data = data
        self.form_type = form_type
        self.children = children

    def __repr__(self):
        return "<%s %s%s>" % (
            self.id.decode("latin1"),
            len(self.data) if self.data is not None else "-",
            " %r" % self.form_type if self.form_type else "",
        )


def parse(data, offset=0, end=None):
    if end is None:
        end = len(data)
    chunks = []
    while offset + 8 <= end:
        cid = data[offset:offset + 4]
        size = struct.unpack(">I", data[offset + 4:offset + 8])[0]
        body = data[offset + 8:offset + 8 + size]
        if len(body) != size:
            raise ValueError("truncated chunk %r at %d" % (cid, offset))
        off = offset + 8 + size
        if cid == b"FORM":
            form_type = body[:4]
            children = parse(body, 4, len(body))
            chunks.append(Chunk(cid, None, form_type, children))
        else:
            chunks.append(Chunk(cid, body))
        offset = off
    return chunks


def serialize(chunks):
    out = bytearray()
    for chunk in chunks:
        if chunk.children is not None:
            body = bytearray(chunk.form_type)
            body += serialize(chunk.children)
        else:
            body = bytearray(chunk.data)
        out += chunk.id
        out += struct.pack(">I", len(body))
        out += body
        if len(body) % 2:
            out += b"\0"
    return bytes(out)


def walk(chunk, depth=0, limit=4):
    pad = "  " * depth
    if chunk.children is not None:
        print("%sFORM %s (%d children)" % (pad, chunk.form_type.decode("latin1", "replace"), len(chunk.children)))
        if depth < limit:
            for child in chunk.children:
                walk(child, depth + 1, limit)
    else:
        preview = chunk.data[:40]
        print("%s%s %d %r" % (pad, chunk.id.decode("latin1", "replace"), len(chunk.data), preview))


def cstr(data):
    return data.split(b"\0")[0].decode("latin1", "replace")


def records(root, depth=0):
    """Yield (name, row_chunk) for a DTII table."""
    for chunk in root.children or []:
        if chunk.children is not None:
            for sub in chunk.children:
                if sub.children is not None:
                    name = cstr(sub.children[0].data) if sub.children else ""
                    yield name, sub
                else:
                    for item in records(sub, depth + 1):
                        yield item


if __name__ == "__main__":
    path = sys.argv[1]
    raw = open(path, "rb").read()
    tree = parse(raw)
    rebuilt = serialize(tree)
    print("size", len(raw), "rebuilt", len(rebuilt), "identical", rebuilt == raw)
    if len(sys.argv) > 2 and sys.argv[2] == "tree":
        for top in tree:
            walk(top, 0, 6)
    if len(sys.argv) > 2 and sys.argv[2] == "records":
        for name, row in records(tree[0]):
            fields = {}
            for leaf in row.children or []:
                if leaf.children is None and b"commands=" in leaf.data:
                    fields["commands"] = cstr(leaf.data)
            print(name, "|", fields.get("commands", ""))
