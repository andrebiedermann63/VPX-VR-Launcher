#!/usr/bin/env python3
"""Writes a COFF object (.syso) with the icon of an .ico file as Windows resources (RT_ICON + RT_GROUP_ICON).
Go links every *.syso in the package folder into the exe, so the exe shows that icon in Explorer."""
import struct, sys

def build(ico_path, out_path):
    ico = open(ico_path, 'rb').read()
    _, typ, count = struct.unpack_from('<HHH', ico, 0)
    assert typ == 1, 'not an icon file'
    images, group = [], b''
    for i in range(count):
        w, h, colors, res, planes, bpp, size, off = struct.unpack_from('<BBBBHHII', ico, 6 + 16 * i)
        images.append(ico[off:off + size])
        group += struct.pack('<BBBBHHIH', w, h, colors, res, planes, bpp, size, i + 1)
    group = struct.pack('<HHH', 0, 1, count) + group

    LANG = 0x0409
    # --- resource directory tree ---------------------------------------------------
    # layout: root dir | type dirs | name dirs | lang dirs ... | data entries | data
    def dir_hdr(n_ids): return struct.pack('<IIHHHH', 0, 0, 0, 0, 0, n_ids)
    n = count
    root_off = 0
    type_icon_off = 16 + 2 * 8                       # root has 2 entries
    type_group_off = type_icon_off + 16 + n * 8
    lang_icon_off = type_group_off + 16 + 8          # n lang dirs, each with one entry
    lang_group_off = lang_icon_off + n * (16 + 8)
    data_entry_off = lang_group_off + 16 + 8
    data_off = data_entry_off + (n + 1) * 16
    blobs = images + [group]
    blob_offs, pos = [], data_off
    for b in blobs:
        pos = (pos + 7) & ~7
        blob_offs.append(pos)
        pos += len(b)
    total = pos

    raw = bytearray(total)
    def put(off, data): raw[off:off + len(data)] = data
    HI = 0x80000000
    put(root_off, dir_hdr(2) + struct.pack('<II', 3, HI | type_icon_off) + struct.pack('<II', 14, HI | type_group_off))
    e = dir_hdr(n)
    for i in range(n):
        e += struct.pack('<II', i + 1, HI | (lang_icon_off + i * 24))
    put(type_icon_off, e)
    put(type_group_off, dir_hdr(1) + struct.pack('<II', 1, HI | lang_group_off))
    for i in range(n):
        put(lang_icon_off + i * 24, dir_hdr(1) + struct.pack('<II', LANG, data_entry_off + i * 16))
    put(lang_group_off, dir_hdr(1) + struct.pack('<II', LANG, data_entry_off + n * 16))
    relocs = []
    for i, b in enumerate(blobs):
        de = data_entry_off + i * 16
        put(de, struct.pack('<IIII', blob_offs[i], len(b), 0, 0))   # OffsetToData fixed up by the linker
        relocs.append(de)
        put(blob_offs[i], b)

    # --- COFF object ------------------------------------------------------------------
    hdr_size = 20 + 40
    raw_ptr = hdr_size
    reloc_ptr = raw_ptr + total
    sym_ptr = reloc_ptr + 10 * len(relocs)
    coff = struct.pack('<HHIIIHH', 0x8664, 1, 0, sym_ptr, 1, 0, 0)
    sect = struct.pack('<8sIIIIIIHHI', b'.rsrc', 0, 0, total, raw_ptr, reloc_ptr, 0, len(relocs), 0, 0x40000040)
    rel = b''.join(struct.pack('<IIH', off, 0, 3) for off in relocs)   # IMAGE_REL_AMD64_ADDR32NB, symbol 0
    sym = struct.pack('<8sIhHBB', b'.rsrc', 0, 1, 0, 3, 0)              # static symbol of section 1
    strtab = struct.pack('<I', 4)
    open(out_path, 'wb').write(coff + sect + bytes(raw) + rel + sym + strtab)

if __name__ == '__main__':
    build(sys.argv[1], sys.argv[2])
