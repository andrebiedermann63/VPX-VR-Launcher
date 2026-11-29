"""Generate the Menger sponge mesh for the VPX VR Launcher world.

Output: menger_sponge.bin (little endian)
  magic  b"MSP1"
  u32    level, u32 face_count
  f32    voxel_size
  then 3 blocks, each: u32 byte_length + data
    1. positions  - Godot Variant encoding of PackedVector3Array (type 36)
    2. custom0    - raw float32 per vertex: face_id + shade * 0.99
    3. indices    - raw int32, 6 per face

Only faces that are visible from the player area at the sponge center are kept.
"""
import struct, sys, time
import numpy as np

LEVEL = 4
SIZE_M = 36.0                  # edge length of the whole sponge in metres
N = 3 ** LEVEL
H = SIZE_M / N                 # voxel size in metres

t0 = time.time()

# --- voxels -----------------------------------------------------------------
idx = np.arange(N)
solid = np.ones((N, N, N), bool)
for k in range(LEVEL):
    d = ((idx // 3 ** k) % 3 == 1).astype(np.int8)
    solid &= (d[:, None, None] + d[None, :, None] + d[None, None, :]) < 2
pad = np.pad(solid, 1)          # pad index = voxel index + 1

def occ(x, y, z):
    """occupancy at integer voxel coords (may be -1 or N)"""
    return pad[x + 1, y + 1, z + 1]

# face ids: 0=+X 1=-X 2=+Y 3=-Y 4=+Z 5=-Z
DIRS = [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]

center = N / 2.0
# eye positions (metres, relative to the sponge center): standing, head moved, seated
eyes_m = np.array([[0, 0, 0], [0.4, 0, 0], [-0.4, 0, 0], [0, 0, 0.4], [0, -0.5, 0], [0, 0.25, 0]])
eyes = center + eyes_m / H

faces = []   # (voxel xyz arrays, face id)
for fid, (dx, dy, dz) in enumerate(DIRS):
    nb = np.roll(pad, (-dx, -dy, -dz), axis=(0, 1, 2))[1:-1, 1:-1, 1:-1]
    xs, ys, zs = np.nonzero(solid & ~nb)
    faces.append((xs, ys, zs, fid))

total = sum(len(f[0]) for f in faces)
print("exposed faces", total)

# --- visibility --------------------------------------------------------------
def face_points(xs, ys, zs, fid, u, v):
    """point on the face (voxel coords), u/v in 0..1 across the face, nudged off the surface"""
    n = np.array(DIRS[fid], float)
    axis = int(np.argmax(np.abs(n)))
    others = [a for a in range(3) if a != axis]
    p = np.stack([xs, ys, zs], 1).astype(float)
    p[:, axis] += 1.0 if n[axis] > 0 else 0.0
    p[:, axis] += 0.02 * n[axis]
    p[:, others[0]] += u
    p[:, others[1]] += v
    return p

def visible_from(points, eye, step=0.3):
    """True where the segment points->eye does not pass through a solid voxel"""
    d = eye[None, :] - points
    length = np.linalg.norm(d, axis=1)
    nsteps = np.ceil(length / step).astype(int)
    vis = np.ones(len(points), bool)
    alive = np.arange(len(points))
    s = 1
    while len(alive):
        t = (s * step) / length[alive]
        done = t >= 1.0
        alive = alive[~done]
        t = t[~done]
        if not len(alive):
            break
        q = points[alive] + d[alive] * t[:, None]
        qi = np.floor(q).astype(int)
        np.clip(qi, -1, N, out=qi)
        hit = pad[qi[:, 0] + 1, qi[:, 1] + 1, qi[:, 2] + 1]
        vis[alive[hit]] = False
        alive = alive[~hit]
        s += 1
    return vis

samples = [(0.5, 0.5), (0.1, 0.1), (0.9, 0.1), (0.1, 0.9), (0.9, 0.9)]
kept = []
for xs, ys, zs, fid in faces:
    n = np.array(DIRS[fid], float)
    keep = np.zeros(len(xs), bool)
    for (u, v) in samples:
        todo = np.nonzero(~keep)[0]
        if not len(todo):
            break
        pts = face_points(xs[todo], ys[todo], zs[todo], fid, u, v)
        for e in eyes:
            front = ((e[None, :] - pts) @ n) > 0      # face must point towards this eye
            cand = np.nonzero(front & ~keep[todo])[0]
            if not len(cand):
                continue
            vis = visible_from(pts[cand], e)
            keep[todo[cand[vis]]] = True
    kept.append((xs[keep], ys[keep], zs[keep], fid))
    print("face dir", fid, "kept", keep.sum(), "of", len(xs), f"{time.time() - t0:.1f}s")

# --- geometry + shading --------------------------------------------------------
pos_list, cus_list, idx_list = [], [], []
base = 0
AO_LEVELS = np.array([0.32, 0.54, 0.78, 1.0])
for xs, ys, zs, fid in kept:
    nF = len(xs)
    if nF == 0:
        continue
    n = np.array(DIRS[fid])
    axis = int(np.argmax(np.abs(n)))
    a1, a2 = [a for a in range(3) if a != axis]
    v = np.stack([xs, ys, zs], 1)
    front = v + n                                   # voxel in front of the face

    # cavity: free distance in front of the face (narrow holes -> darker)
    free = np.zeros(nF)
    cur = front.copy()
    alive = np.ones(nF, bool)
    for dist in range(1, 10):
        o = occ(cur[:, 0].clip(-1, N), cur[:, 1].clip(-1, N), cur[:, 2].clip(-1, N))
        outside = (cur < 0).any(1) | (cur >= N).any(1)
        stop = alive & o & ~outside
        free[stop] = dist - 1
        alive &= ~stop
        cur = cur + n
    free[alive] = 9
    cavity = 0.25 + 0.75 * np.clip(free / 7.0, 0, 1) ** 0.7

    # 4 corners in order (u,v): (0,0) (1,0) (1,1) (0,1)
    corners = [(0, 0), (1, 0), (1, 1), (0, 1)]
    p0 = v.astype(float)
    p0[:, axis] += 1.0 if n[axis] > 0 else 0.0
    verts = np.zeros((nF, 4, 3))
    shade = np.zeros((nF, 4))
    for ci, (cu, cv) in enumerate(corners):
        p = p0.copy()
        p[:, a1] += cu
        p[:, a2] += cv
        verts[:, ci] = p
        s1 = np.zeros(3, int); s1[a1] = 1 if cu else -1
        s2 = np.zeros(3, int); s2[a2] = 1 if cv else -1
        side1 = occ(*(front + s1).T.clip(-1, N))
        side2 = occ(*(front + s2).T.clip(-1, N))
        corn = occ(*(front + s1 + s2).T.clip(-1, N))
        ao = np.where(side1 & side2, 0, 3 - (side1.astype(int) + side2 + corn))
        shade[:, ci] = AO_LEVELS[ao] * cavity

    # winding: counter-clockwise seen from the front (Godot: front faces are clockwise
    # in screen space with default cull mode, so we build CCW-from-outside and flip below)
    a = verts[:, 1] - verts[:, 0]
    b = verts[:, 3] - verts[:, 0]
    nrm = np.cross(a, b)
    flip = (nrm @ n) < 0
    order = np.array([0, 1, 2, 0, 2, 3])
    order_f = np.array([0, 2, 1, 0, 3, 2])
    tri = np.where(flip[:, None], order_f[None, :], order[None, :])   # CCW from outside
    # Godot uses clockwise front faces -> reverse
    tri = tri[:, ::-1]

    pos_list.append(((verts.reshape(-1, 3) - center) * H).astype(np.float32))
    cus_list.append((fid + np.clip(shade, 0, 1) * 0.99).reshape(-1).astype(np.float32))
    idx_list.append((tri + base + np.arange(nF)[:, None] * 4).reshape(-1).astype(np.int32))
    base += nF * 4

pos = np.concatenate(pos_list)
cus = np.concatenate(cus_list)
ind = np.concatenate(idx_list)
face_count = len(ind) // 6
print("faces kept", face_count, "vertices", len(pos), f"{time.time() - t0:.1f}s")

out = sys.argv[1] if len(sys.argv) > 1 else "menger_sponge.bin"
with open(out, "wb") as f:
    f.write(b"MSP1")
    f.write(struct.pack("<IIf", LEVEL, face_count, H))
    var = struct.pack("<II", 36, len(pos)) + pos.tobytes()          # PackedVector3Array
    for blob in (var, cus.tobytes(), ind.tobytes()):
        f.write(struct.pack("<I", len(blob)))
        f.write(blob)
np.savez_compressed("sponge_debug.npz", pos=pos, cus=cus, ind=ind)
print("written", out)
