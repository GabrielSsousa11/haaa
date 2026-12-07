"""Parser for the compact string tables of milestone 2.

Each non-empty line: key | pt_BR | en | es   (lines starting with # are comments)
"""


def parse(text: str) -> dict:
    out = {}
    for raw in text.strip().splitlines():
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        parts = [p.strip() for p in line.split(" | ")]
        if len(parts) != 4:
            raise ValueError(f"bad line ({len(parts)} cols): {line[:80]}")
        if parts[0] in out:
            raise ValueError(f"duplicate key {parts[0]}")
        out[parts[0]] = tuple(parts[1:])
    return out
