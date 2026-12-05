#!/usr/bin/env python3
"""Byte-exact reader/writer for SWG DataTable IFF (DTII 0001) files.

Rows are kept as raw cell slices.  A rewrite rebuilds only the ROWS chunk and
splices it into the original file, patching the ROWS size and both enclosing
FORM sizes, so every other byte stays identical.

Numbers inside the DTII payload are little-endian; IFF chunk sizes are
big-endian.
"""
import struct
import sys


def _chunks(data, start, end):
    out = []
    off = start
    while off + 8 <= end:
        cid = data[off:off + 4]
        size = struct.unpack('>I', data[off + 4:off + 8])[0]
        out.append((cid, off, size))
        off += 8 + size
    return out


class DataTable:
    def __init__(self, data):
        self.raw = data
        if data[0:4] != b'FORM' or data[8:12] != b'DTII':
            raise ValueError('not a DTII FORM')
        if data[12:16] != b'FORM':
            raise ValueError('missing inner FORM')
        inner_size = struct.unpack('>I', data[16:20])[0]
        self.version = data[20:24]
        self.header_len = 24
        chunks = _chunks(data, 24, 20 + inner_size)
        self.chunk_order = [c[0] for c in chunks]
        self.chunk_raw = {}
        self.rows_chunk = None
        for cid, off, size in chunks:
            self.chunk_raw[cid] = data[off + 8:off + 8 + size]
            if cid == b'ROWS':
                self.rows_chunk = (off, size)
        if self.rows_chunk is None:
            raise ValueError('no ROWS chunk')
        self.cols, self.types = self._parse_schema(
            self.chunk_raw[b'COLS'], self.chunk_raw[b'TYPE'])
        self._parse_rows()

    @staticmethod
    def _parse_schema(cols_blob, types_blob):
        n = struct.unpack('<I', cols_blob[0:4])[0]
        parts = cols_blob[4:].split(b'\0')
        cols = [p.decode('latin-1') for p in parts[:n]]
        tparts = [p for p in types_blob.split(b'\0') if p]
        types = [chr(t[0]) for t in tparts][:n]
        if len(types) < n:
            raise ValueError('type count %d < column count %d' % (len(types), n))
        return cols, types

    def _cell_len(self, blob, off, t):
        if t == 's':
            end = blob.index(b'\0', off)
            return end + 1 - off
        if t == 'h':
            return 4
        return 4

    def _parse_rows(self):
        blob = self.chunk_raw[b'ROWS']
        count = struct.unpack('<I', blob[0:4])[0]
        off = 4
        self.rows = []
        for _ in range(count):
            cells = []
            for t in self.types:
                n = self._cell_len(blob, off, t)
                cells.append(blob[off:off + n])
                off += n
            self.rows.append(cells)
        if off != len(blob):
            raise ValueError('row parse ended at %d of %d' % (off, len(blob)))

    def get(self, row, col):
        i = self.cols.index(col)
        raw = row[i]
        if self.types[i] == 's':
            return raw[:-1].decode('latin-1')
        return struct.unpack('<i', raw)[0]

    def find(self, name):
        for row in self.rows:
            if self.get(row, 'NAME') == name:
                return row
        return None

    def set_string(self, row, col, value):
        i = self.cols.index(col)
        if self.types[i] != 's':
            raise TypeError('%s is not a string column' % col)
        row[i] = value.encode('latin-1') + b'\0'

    def set_int(self, row, col, value):
        i = self.cols.index(col)
        row[i] = struct.pack('<i', value)

    def rows_blob(self):
        return struct.pack('<I', len(self.rows)) + b''.join(
            b''.join(cells) for cells in self.rows)

    def rebuild(self):
        blob = self.rows_blob()
        off, old_size = self.rows_chunk
        old_total = 8 + old_size
        new_total = 8 + len(blob)
        delta = new_total - old_total
        out = bytearray(
            self.raw[:off] + b'ROWS' + struct.pack('>I', len(blob)) + blob +
            self.raw[off + old_total:])
        outer = struct.unpack('>I', out[4:8])[0]
        inner = struct.unpack('>I', out[16:20])[0]
        out[4:8] = struct.pack('>I', outer + delta)
        out[16:20] = struct.pack('>I', inner + delta)
        return bytes(out)


def load(path):
    return DataTable(open(path, 'rb').read())


def main():
    path = sys.argv[1]
    want = sys.argv[2:] or None
    dt = DataTable(open(path, 'rb').read())
    print('cols', len(dt.cols), 'rows', len(dt.rows), 'chunks', dt.chunk_order)
    for i, (c, t) in enumerate(zip(dt.cols, dt.types)):
        print('  %2d %-28s %s' % (i, c, t))
    for row in dt.rows:
        name = dt.get(row, dt.cols[0])
        if want and not any(w.lower() in str(name).lower() for w in want):
            continue
        print({c: dt.get(row, c) for c in dt.cols})


if __name__ == '__main__':
    main()
