"""Build one STL with everything: OpenSCAD assembly + hulls/rig mesh.

The hull mesh in hobie14_hulls.scad is not a closed solid, so OpenSCAD's CGAL
export drops it. This bypasses OpenSCAD: parse the mesh directly, put it in
the boat frame (scale + translate from hobie14_hydrofoils.scad), patch the
deck holes in the hull parts only, and concatenate it with the assembly STL.
The rig/sails are open surfaces by nature and go in as-is; STL viewers render
triangle soup fine without watertightness.

Run from the repo dir. Writes hobie14_hydrofoils_full.stl.
"""
import re

import numpy as np
import trimesh

MESH_IN = 167 / 1031
# boat() transform in hobie14_hydrofoils.scad:
#   translate([0, -mesh_cl_y * MESH_IN, -mesh_wl_z * MESH_IN]) scale(MESH_IN)
TRANSLATE = np.array([0.0, 46.15 * MESH_IN, 670.0 * MESH_IN])

txt = open("hobie14_hulls.scad").read()
pi = txt.find("points=[")
fi = txt.find("faces=", pi)
pts = re.findall(r"\[(-?\d+\.\d+),(-?\d+\.\d+),(-?\d+\.\d+)\]", txt[pi:fi])
faces = re.findall(r"\[(\d+),(\d+),(\d+)\]", txt[fi:])
verts = np.array([[float(a), float(b), float(c)] for a, b, c in pts])
tris = np.array([[int(a), int(b), int(c)] for a, b, c in faces])
print(f"hull mesh: {len(verts)} vertices, {len(tris)} triangles")

hull = trimesh.Trimesh(vertices=verts, faces=tris, process=True)
print(f"after merge_vertices: {len(hull.vertices)} vertices, {len(hull.faces)} faces")
hull.apply_scale(MESH_IN)
hull.apply_translation(TRANSLATE)

parts = hull.split(only_watertight=False)
print(f"connected components: {len(parts)}")
hull_parts, rig_parts = [], []
for i, p in enumerate(parts):
    b = p.bounds
    kind = "rig" if b[1][2] > 20 else "hull"
    print(f"  part {i}: {len(p.faces)} tris, "
          f"X {b[0][0]:.1f}..{b[1][0]:.1f}  Y {b[0][1]:.1f}..{b[1][1]:.1f}  "
          f"Z {b[0][2]:.1f}..{b[1][2]:.1f}  -> {kind}")
    (rig_parts if kind == "rig" else hull_parts).append(p)

repaired = []
for p in hull_parts:
    p.merge_vertices()
    if not p.is_winding_consistent:
        p.fix_normals()
    before = len(p.faces)
    p.fill_holes()
    print(f"  hull part: {before} -> {len(p.faces)} tris after fill_holes, "
          f"watertight={p.is_watertight}, volume={p.volume:.0f} in^3")
    repaired.append(p)

assembly = trimesh.load("hobie14_hydrofoils.stl")
if isinstance(assembly, trimesh.Scene):
    assembly = trimesh.util.concatenate(list(assembly.geometry.values()))
print(f"assembly STL: {len(assembly.faces)} tris")

full = trimesh.util.concatenate([assembly] + repaired + rig_parts)
print(f"combined: {len(full.faces)} tris")
b = full.bounds
print(f"bounds X {b[0][0]:.1f}..{b[1][0]:.1f} ({b[1][0]-b[0][0]:.1f} in)")
print(f"bounds Y {b[0][1]:.1f}..{b[1][1]:.1f} ({b[1][1]-b[0][1]:.1f} in)")
print(f"bounds Z {b[0][2]:.1f}..{b[1][2]:.1f} ({b[1][2]-b[0][2]:.1f} in)")
full.export("hobie14_hydrofoils_full.stl")
print("wrote hobie14_hydrofoils_full.stl")
