#!/usr/bin/env python3
"""image-window.py -- how Finder shows the disk image of 14unch3r (docs/plans/signed-app.md, 3.7): a window of a fixed
size with no bars, large icons at fixed places, and a picture behind them. Run by common/sign-launcher.sh on the image
while it can still be written to. Finder keeps all of that in the volume's .DS_Store, and no program of Apple's writes
one but Finder itself; so it is written here, whole, by the form Finder reads. Nothing is asked of Finder.

    python3 -I image-window.py <mounted volume> <width> <height> <icon size> <app's x> <folder's x> <icons' y>

The numbers are the ones `launcher-window --image-background` prints, so the picture and the icons come from one
place. The volume is an HFS+ one that holds 14unch3r.app, Applications and .background/background.tiff.

The picture is named by an alias record, also written here. The one macOS makes holds the signing Mac's disk name and the
path of the image on it; this one holds the volume's own name, dates and file numbers and nothing else.
Exit 0 = written; 1 = not, and said.
"""
import os
import plistlib
import struct
import subprocess
import sys

PICTURE = ".background/background.tiff"
TITLE_BAR = 28          # WindowBounds counts it
MAC_EPOCH = 2082844800  # 1904 to 1970, in seconds


def alias(volume, name):
    """An alias record, version 2, for PICTURE on a volume that will be mounted at /Volumes/<name>."""
    folder, file = PICTURE.split("/")
    root, inside, picture = (os.stat(os.path.join(volume, p)) for p in ("", folder, PICTURE))
    born = [int(s.st_birthtime) + MAC_EPOCH for s in (root, picture)]
    head = struct.pack(">h28pI2shI64pII4s4shhI2s10s", 0, name.encode(), born[0], b"H+", 5, inside.st_ino, file.encode(),
                       picture.st_ino, born[1], b"", b"", -1, -1, 0, b"", b"")
    wide = lambda s: struct.pack(">H", len(s)) + s.encode("utf-16-be")
    tags = [(0, folder.encode()), (1, struct.pack(">I", inside.st_ino)), (2, f"{name}:{folder}:{file}".encode()),
            (14, wide(file)), (15, wide(name)), (16, struct.pack(">Q", born[0] << 16)), (17, struct.pack(">Q", born[1] << 16)),
            (18, f"/{PICTURE}".encode()), (19, f"/Volumes/{name}".encode())]
    body = b"".join(struct.pack(">hh", t, len(d)) + d + b"\0" * (len(d) % 2) for t, d in tags) + struct.pack(">hh", -1, 0)
    return struct.pack(">4sHH", b"", 8 + len(head) + len(body), 2) + head + body


def records(volume, name, width, height, icon, left, right, down):
    """What Finder is told: (file name, what, its value), in the order the file keeps them."""
    blob = lambda b: b"blob" + struct.pack(">I", len(b)) + b
    plist = lambda d: blob(plistlib.dumps(d, fmt=plistlib.FMT_BINARY))
    at = lambda x, y: blob(struct.pack(">IIII", x, y, 0xFFFFFFFF, 0xFFFF0000))
    window = {k: False for k in ("ContainerShowSidebar", "ShowPathbar", "ShowSidebar", "ShowStatusBar", "ShowTabView", "ShowToolbar")}
    window.update(SidebarWidth=0, WindowBounds="{{300, 240}, {%d, %d}}" % (width, height + TITLE_BAR))
    icons = {"viewOptionsVersion": 1, "arrangeBy": "none", "iconSize": float(icon), "textSize": 14.0, "labelOnBottom": True,
             "showItemInfo": False, "showIconPreview": True, "gridSpacing": 100.0, "gridOffsetX": 0.0, "gridOffsetY": 0.0,
             "scrollPositionX": 0.0, "scrollPositionY": 0.0, "backgroundType": 2, "backgroundImageAlias": alias(volume, name),
             "backgroundColorRed": 1.0, "backgroundColorGreen": 1.0, "backgroundColorBlue": 1.0}
    found = [(".", b"bwsp", plist(window)), (".", b"icvp", plist(icons)), (".", b"vSrn", b"long" + struct.pack(">I", 1)),
             (".background", b"Iloc", at(width // 2, height + 400)),   # out of sight where hidden files are shown
             ("14unch3r.app", b"Iloc", at(left, down)), ("Applications", b"Iloc", at(right, down))]
    return sorted(found, key=lambda r: (r[0].lower(), r[1]))


def store(found):
    """The .DS_Store: a tree of one leaf in a buddy-allocated file. Places are counted from its fifth byte."""
    leaf = struct.pack(">II", 0, len(found))
    for file, what, value in found:
        leaf += struct.pack(">I", len(file)) + file.encode("utf-16-be") + what + value
    if len(leaf) > 4096:
        raise ValueError("the layout is larger than one block")
    tree = struct.pack(">IIIII", 2, 0, len(found), 1, 4096)   # the leaf is block 2
    blocks = [2048 | 11, 32 | 5, 4096 | 12]                   # place, and the power of two that is its size
    info = struct.pack(">II", len(blocks), 0) + b"".join(struct.pack(">I", b) for b in blocks) + bytes(4 * (256 - len(blocks)))
    info += struct.pack(">I", 1) + b"\x04DSDB" + struct.pack(">I", 1)
    for power in range(32):   # what is free: one block of each size that the three and the head leave over
        free = 6 <= power <= 10 or 13 <= power <= 30
        info += struct.pack(">II", 1, 1 << power) if free else struct.pack(">I", 0)
    file = bytearray(8192)
    for place, part in ((0, b"Bud1" + struct.pack(">III", 2048, 2048, 2048)), (32, tree), (2048, info), (4096, leaf)):
        file[place:place + len(part)] = part
    return struct.pack(">I", 1) + bytes(file)


def main(volume, *numbers):
    answer = subprocess.run(["/usr/sbin/diskutil", "info", "-plist", volume], capture_output=True, check=True).stdout
    about = plistlib.loads(answer)
    if about["FilesystemType"] != "hfs":
        raise ValueError("the volume is not an HFS+ one")
    data = store(records(volume, about["VolumeName"], *map(int, numbers)))
    with open(os.path.join(volume, ".DS_Store"), "wb") as f:
        f.write(data)


if __name__ == "__main__":
    if len(sys.argv) != 8:
        sys.exit("usage: image-window.py <mounted volume> <width> <height> <icon size> <app's x> <folder's x> <icons' y>")
    try:
        main(*sys.argv[1:])
    except (OSError, ValueError, KeyError, struct.error, subprocess.CalledProcessError) as e:
        sys.exit(f"the image's window could not be laid out: {e}")
