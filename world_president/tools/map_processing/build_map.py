"""Convert Natural Earth 1:50m admin-0 polygons into the game's map file.

Output: data/maps/world.json
  * Equirectangular projection: x = lon * SCALE, y = -lat * SCALE.
  * Two levels of detail (Douglas-Peucker, no external dependencies):
      "hi" for zoomed-in views, "lo" for the world view.
  * Every feature is tagged as:
      country   - one of the 195 playable states
      territory - dependency of a sovereign state (not playable)
      disputed  - territory with contested status, shown neutrally (not playable)

Usage: python3 tools/map_processing/build_map.py
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(ROOT / "tools" / "data_import"))
from reference_data import PLAYABLE  # noqa: E402

SRC = ROOT / "tools" / "data_import" / "cache" / "ne_50m_admin_0.geojson"
OUT = ROOT / "data" / "maps" / "world.json"
SCALE = 10.0
TOL_HI = 0.04   # degrees
TOL_LO = 0.25
MIN_AREA_LO = 0.6  # square degrees: tiny islands are dropped from the low LOD
NE_CODE_FIX = {"SDS": "SSD", "PSX": "PSE"}
DISPUTED = {"KOS", "SOL", "CYN", "SAH", "TWN"}


def _perp_dist(p, a, b) -> float:
    (x, y), (x1, y1), (x2, y2) = p, a, b
    dx, dy = x2 - x1, y2 - y1
    if dx == 0 and dy == 0:
        return math.hypot(x - x1, y - y1)
    t = max(0.0, min(1.0, ((x - x1) * dx + (y - y1) * dy) / (dx * dx + dy * dy)))
    return math.hypot(x - (x1 + t * dx), y - (y1 + t * dy))


def simplify(points: list, tol: float) -> list:
    """Iterative Douglas-Peucker."""
    if len(points) < 4:
        return points
    keep = [False] * len(points)
    keep[0] = keep[-1] = True
    stack = [(0, len(points) - 1)]
    while stack:
        s, e = stack.pop()
        best, idx = 0.0, -1
        for i in range(s + 1, e):
            d = _perp_dist(points[i], points[s], points[e])
            if d > best:
                best, idx = d, i
        if best > tol and idx > 0:
            keep[idx] = True
            stack.append((s, idx))
            stack.append((idx, e))
    return [p for p, k in zip(points, keep) if k]


def _segments_cross(a, b, c, d) -> bool:
    def orient(p, q, r):
        return (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0])
    o1, o2, o3, o4 = orient(a, b, c), orient(a, b, d), orient(c, d, a), orient(c, d, b)
    return (o1 > 0) != (o2 > 0) and (o3 > 0) != (o4 > 0) and o1 * o2 < 0 and o3 * o4 < 0


def self_intersects(ring: list) -> bool:
    """O(n^2) check with a bounding-box prefilter; rings are small after simplification."""
    n = len(ring)
    segs = [(ring[i], ring[(i + 1) % n]) for i in range(n)]
    boxes = [(min(a[0], b[0]), max(a[0], b[0]), min(a[1], b[1]), max(a[1], b[1])) for a, b in segs]
    for i in range(n):
        bi = boxes[i]
        for j in range(i + 2, n):
            if i == 0 and j == n - 1:
                continue
            bj = boxes[j]
            if bi[1] < bj[0] or bj[1] < bi[0] or bi[3] < bj[2] or bj[3] < bi[2]:
                continue
            if _segments_cross(*segs[i], *segs[j]):
                return True
    return False


def simplify_valid(points: list, tol: float) -> list:
    """Simplify, then halve the tolerance until the ring does not self-intersect."""
    while tol > 0.002:
        r = simplify(points + [points[0]], tol)[:-1]
        if len(r) >= 3 and not self_intersects(r):
            return r
        tol /= 2
    return points


def ring_area(points: list) -> float:
    return abs(sum(x1 * y2 - x2 * y1 for (x1, y1), (x2, y2) in zip(points, points[1:] + points[:1]))) / 2


def project(points: list) -> list:
    out = []
    for lon, lat in points:
        out.append(round(lon * SCALE, 2))
        out.append(round(-lat * SCALE, 2))
    return out


def outer_rings(geometry: dict) -> list:
    """Outer rings only; holes are ignored (rendered over by the enclosed feature)."""
    if geometry["type"] == "Polygon":
        return [geometry["coordinates"][0]]
    return [poly[0] for poly in geometry["coordinates"]]


def main() -> None:
    gj = json.loads(SRC.read_text())
    playable = set(PLAYABLE)
    features = []
    seen = set()
    for f in gj["features"]:
        p = f["properties"]
        code = NE_CODE_FIX.get(p["ADM0_A3"], p["ADM0_A3"])
        if code == "ATA":
            continue  # Antarctica is outside the scope of the political map
        kind = "country" if code in playable else ("disputed" if code in DISPUTED or p["TYPE"] in ("Disputed", "Indeterminate") else "territory")
        sov = NE_CODE_FIX.get(p["SOV_A3"], p["SOV_A3"])
        hi, lo = [], []
        for ring in outer_rings(f["geometry"]):
            pts = [(float(x), float(y)) for x, y in ring[:-1]]
            h = simplify_valid(pts, TOL_HI)
            if len(h) < 3:
                h = pts  # micro-states: keep the original ring
            if len(h) >= 3:
                hi.append(project(h))
            if ring_area(pts) >= MIN_AREA_LO:
                l = simplify_valid(pts, TOL_LO)
                if len(l) >= 3:
                    lo.append(project(l))
        if not hi:
            continue
        if not lo:  # keep at least the largest ring so the feature stays visible
            lo = [max(hi, key=lambda r: ring_area(list(zip(r[::2], r[1::2]))))]
        lon, lat = p.get("LABEL_X"), p.get("LABEL_Y")
        features.append({
            "id": code, "kind": kind, "sovereign": sov if kind != "country" else code,
            "name": {"en": p["NAME_EN"], "pt_BR": p["NAME_PT"], "es": p["NAME_ES"]},
            "label": [round(lon * SCALE, 1), round(-lat * SCALE, 1)],
            "hi": hi, "lo": lo,
        })
        seen.add(code)
    missing = sorted(playable - seen)
    doc = {"schema_version": 1, "projection": "equirectangular", "scale": SCALE,
           "source": "Natural Earth 1:50m admin-0 countries (public domain)",
           "note": "Borders shown follow Natural Earth de facto boundaries; disputed areas are drawn neutrally and are not playable.",
           "countries_without_polygon": missing, "features": features}
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(doc, ensure_ascii=False, separators=(",", ":")))
    npts = sum(len(r) // 2 for f in features for r in f["hi"])
    nlo = sum(len(r) // 2 for f in features for r in f["lo"])
    print(f"wrote {OUT.relative_to(ROOT)}: {len(features)} features, hi={npts} pts, lo={nlo} pts, "
          f"{OUT.stat().st_size // 1024} KiB, playable without polygon: {missing}")


if __name__ == "__main__":
    main()
