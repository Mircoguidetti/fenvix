"""Six small baseline JPEG images of random content, as C++ words for the harness (standard Huffman tables: the default of core_jpeg). Needs pillow==11.3.0."""
import io
import random
import sys

from PIL import Image

rng = random.Random(20261224); names, sizes = [], []
with open(sys.argv[1], "w") as out:
    out.write("#include <cstddef>\n#include <cstdint>\n")
    for k in range(6):
        w, h = rng.choice((16, 32, 48)), rng.choice((16, 32)); image = Image.new("RGB", (w, h)); base = [rng.randrange(256) for _ in range(3)]
        image.putdata([tuple(max(0, min(255, b + rng.randrange(-60, 60) + 3 * x)) for b in base) for y in range(h) for x in range(w)])
        f = io.BytesIO(); image.save(f, "JPEG", quality=rng.choice((50, 75, 90)), subsampling=(0, 2)[k % 2]); data = f.getvalue(); data += b"\0" * (-len(data) % 4)
        words = [int.from_bytes(data[i:i + 4], "little") for i in range(0, len(data), 4)]
        out.write(f"static const uint32_t jpeg_{k}[] = {{{', '.join(hex(x) for x in words)}}};\n"); names.append(f"jpeg_{k}"); sizes.append(str(len(words)))
    out.write(f"static const uint32_t* const jpeg_data[] = {{{', '.join(names)}}};\nstatic const size_t jpeg_size[] = {{{', '.join(sizes)}}};\n")
