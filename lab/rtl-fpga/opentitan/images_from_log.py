"""Takes the memory images printed by programs.sh out of a GitHub Actions log and checks their sha256.

python3 -I images_from_log.py LOG EMPTY_FOLDER"""
import base64
import hashlib
import lzma
import os
import re
import sys

os.makedirs(sys.argv[2], exist_ok=True)
if os.listdir(sys.argv[2]): sys.exit("the folder is not empty")
name, count = None, 0
for line in open(sys.argv[1], encoding="utf-8", errors="replace"):
    line = re.sub(r"^\ufeff?\d{4}-\d\d-\d\dT\S+Z ", "", line).strip()
    if m := re.fullmatch(r"FILE-BEGIN ([\w.-]+) ([0-9a-f]{64})", line):
        if name: sys.exit(f"{name}: no end")
        name, want, parts = m[1], m[2], []
    elif name and line == f"FILE-END {name}":
        data = lzma.decompress(base64.b64decode("".join(parts), validate=True))
        if hashlib.sha256(data).hexdigest() != want: sys.exit(f"{name}: wrong sha256")
        with open(os.path.join(sys.argv[2], name), "wb") as f: f.write(data)
        print(want[:16], len(data), name); name, count = None, count + 1
    elif name: parts.append(line)
if name or not count: sys.exit("the log is cut or holds no file")
