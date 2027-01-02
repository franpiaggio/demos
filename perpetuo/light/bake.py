#!/usr/bin/env python3
# Runs ./bake and packs the light into ../datos. Needs numpy, scipy and opencv.
# python3 bake.py [rays tiles] [rays board] [side board] [rays corners]
import base64, json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
import cv2, numpy as np, scipy.sparse as sp
from scipy.spatial import cKDTree

os.chdir(os.path.dirname(os.path.abspath(__file__)))
os.makedirs('out', exist_ok=True)
DATA = '../datos/'
KNIGHTS = (2, 12, 19, 26)
rays = [int(x) for x in sys.argv[1:5]] + [96, 96, 384, 256][len(sys.argv) - 1:]
linear = lambda a: (a / 255.0) ** 2.2
coded = lambda a, top=255: np.clip(np.maximum(a, 0) ** (1 / 2.2) * top + 0.5, 0, top)
blur = lambda a, s: cv2.GaussianBlur(a, (0, 0), s)


def tiles():
    """Sixteen in a row, each with its border repeated so that it goes around without a seam."""
    out = np.zeros((8 * 66, 16 * 34, 3), np.uint8)
    around = lambda a: np.hstack([a[:, -3:], a, a[:, :3]])
    for move in range(4):
        for k, t in enumerate(np.fromfile(f'out/tiles{move}.bin', np.uint8).reshape(32, 64, 32, 3)):
            t = linear(t.astype(np.float32))
            if k in KNIGHTS:  # two halves that say different things
                t = np.vstack([blur(around(h), 1.2)[:, 2:36] for h in (t[:32], t[32:])])
                t = np.vstack([t[:1], t, t[-1:]])
            else:
                t = blur(around(cv2.copyMakeBorder(t, 3, 3, 0, 0, cv2.BORDER_REPLICATE)), 0.75)[2:68, 2:36]
            y, x = divmod(k + 32 * move, 16)
            out[y * 66:y * 66 + 66, x * 34:x * 34 + 34] = coded(t)
    cv2.imwrite(DATA + 'luz_piezas.png', out[..., ::-1])


def board():
    """Fills what the pieces cover and takes the noise out without losing the contact shadows."""
    maps = []
    for move in range(4):
        a = np.fromfile(f'out/board{move}.bin', np.uint8)
        side = int((a.size / 3) ** 0.5)
        a = a.reshape(side, side, 3)
        seen = 1 - cv2.dilate((a.max(-1) == 0).astype(np.uint8), np.ones((3, 3), np.uint8)).astype(np.float32)
        light, full, known = linear(a.astype(np.float32)), None, seen.copy()
        full = light.copy()
        for s in (1.0, 2.0, 4.0, 8.0, 16.0):
            near, weight = blur(light * seen[..., None], s), blur(seen, s)
            fill = (known < 0.5) & (weight > 0.05)
            full[fill] = (near / np.maximum(weight, 1e-4)[..., None])[fill]
            known[fill] = 1
        maps.append(coded(np.exp(cv2.bilateralFilter(np.log(full + 0.02).astype(np.float32), 0, 0.16, 2.2 * side / 256)) - 0.02).astype(np.uint8))
    cv2.imwrite(DATA + 'luz_tablero.png', np.vstack([np.hstack(maps[:2]), np.hstack(maps[2:])])[..., ::-1])


def even(v, tri, c, times=8):
    """Evens each corner out with its neighbours, when they face the same way and are lit alike."""
    n, p, q = len(v), v[:, :3].astype(float), v[:, 3:6].astype(float)
    q /= np.maximum(np.linalg.norm(q, axis=1, keepdims=True), 1e-9)
    facing = lambda e: np.einsum('ij,ij->i', q[e[:, 0]], q[e[:, 1]])
    twins = cKDTree(p).query_pairs(np.linalg.norm(np.ptp(p, axis=0)) * 1e-6, output_type='ndarray')
    twins = twins[facing(twins) > 0.97]
    e = np.vstack([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]]).astype(int)
    e = np.unique(np.vstack([e, e[:, ::-1]]), axis=0)
    far = np.linalg.norm(p[e[:, 0]] - p[e[:, 1]], axis=1)
    e, far = e[far > 0], far[far > 0]
    order = np.lexsort((far, e[:, 0]))
    first, last = (np.searchsorted(e[order, 0], np.arange(n), side=s) for s in ('left', 'right'))
    usual = np.where(last > first, far[order][np.minimum((first + last) // 2, len(far) - 1)], 1.0)
    weight = np.maximum(facing(e), 0) ** 16 / (1 + (far / usual[e[:, 0]]) ** 2)
    a, b = twins[:, 0], twins[:, 1]
    same = sp.coo_matrix((np.ones(len(a) * 2), (np.r_[a, b], np.r_[b, a])), shape=(n, n)).tocsr()
    join = lambda c: (c + same @ c) / (1 + np.asarray(same.sum(1)))
    for _ in range(times):
        c = join(c)
        y = np.log(c @ np.array([0.3, 0.6, 0.1]) + 0.01)
        w = sp.coo_matrix((weight * np.exp(-(y[e[:, 0]] - y[e[:, 1]]) ** 2 / 0.18), (e[:, 0], e[:, 1])), shape=(n, n)).tocsr()
        c = (c + w @ c) / (1 + np.asarray(w.sum(1)))
    return join(c)


def corners():
    """Ten bits for each colour."""
    raw, mesh = np.fromfile('out/corners.bin', np.uint8).reshape(-1, 4), open('out/meshes.bin', 'rb').read()
    at, done, out = 0, 0, []
    while at < len(mesh):
        n, m = (int(x) for x in np.frombuffer(mesh, np.uint32, 2, at))
        v = np.frombuffer(mesh, np.float32, n * 8, at + 8).reshape(-1, 8)
        tri = np.frombuffer(mesh, np.uint32, m, at + 8 + n * 32).reshape(-1, 3)
        c = linear(raw[done:done + n, :3])
        out.append(even(v, tri, c) if c.max() > 0 else c)
        at, done = at + 8 + n * 32 + m * 4, done + n
    r, g, b = coded(np.vstack(out), 1023).astype(np.uint32).T
    return (r | g << 10 | b << 20 | np.uint32(3) << 30).astype(np.uint32).tobytes()


shapes = json.load(open(DATA + 'formas.json'))
knight = bytearray(base64.b64decode(shapes['caballo']))
open('out/knight.bin', 'wb').write(knight)
jobs = [('board', m, rays[1], rays[2]) for m in range(4)] + [('tiles', m, rays[0], 0) for m in range(4)]
jobs += [('corners', 1, rays[3], 0), ('folds', 0, 0, 0), ('meshes', 0, 0, 0)]
with ThreadPoolExecutor(os.cpu_count()) as pool:
    list(pool.map(lambda j: subprocess.run(['./bake', *map(str, j)], check=True), jobs))
tiles()
board()
for i, x in enumerate(open('out/folds.bin', 'rb').read()):  # how much the knight hides from itself
    knight[8 + i * 10 + 9] = x
text = lambda b: base64.b64encode(bytes(b)).decode()
json.dump({'caballo': text(knight), 'luz': text(corners())}, open(DATA + 'formas.json', 'w'), separators=(',', ':'))
