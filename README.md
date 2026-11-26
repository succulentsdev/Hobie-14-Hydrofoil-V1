# Hobie 14 Hydrofoil V1

Parametric OpenSCAD model of a hydrofoil conversion for a Hobie 14 Turbo catamaran. All dimensions in inches.

![Main J-foils in blue with pylon collar mounts in red, rudder T-foils in orange, foils-only view](hobie14_foils_only.png)

![Full assembly from the side at water level: hull, crossbars, and the J-foil hanging below](hobie14_full.png)

## What it is

Surface-piercing main foils on the front pylons plus T-foil elevators on the rear rudders. Three main foil variants in one file, picked with `main_type`:

- `outboard_J` (default): strut in a collar on the front corner-fitting block, panel runs up and outboard
- `inboard_Z`: strut clamped to the front crossbar inboard of the hull, diagonal down-inboard, horizontal tip
- `outboard_inward`: collar on the pylon bolt with an outrigger arm, panel angles inboard and up under the keel

Lifting segments are NACA 4412, strut is NACA 0015. Sized for 395 lb all-up and about 9.5 kt takeoff on the J at 30 degrees. The file also runs the hydrodynamics for each variant: takeoff speed, flight clearance, roll stiffness, mount moment.

## Status

Design prototype. Not water-tested. The first gate before building is a towed single-foil test lifting 130 lb at 10 kt.

## Use

Open `hobie14_hydrofoils.scad` in OpenSCAD. `view_mode` picks `full_assembly`, `mount_detail`, or `foils_only`. Set `export_part` to export one part as STL: `mount`, `main_foil`, `rudder_tfoil`, or `frame` (port side).

## Files

- `hobie14_hydrofoils.scad` — the assembly
- `HobieFoilBracket.scad` — mounts, airfoil and strut sections
- `hobie14_hulls.scad` — hulls and rig, reference geometry
- `hobie14_hydrofoils.stl` — the assembly as STL: frame, mounts, main foils, rudder T-foils. The hulls and rig are not in the STL because the hull mesh is not a closed solid and OpenSCAD drops it on export. The waterline plate is left out on purpose.
- `hobie14_hydrofoils_full.stl` — everything in one file: the assembly above plus the hulls and rig (23,841 triangles, bounds 177.0 x 148.0 x 289.6 in). Built by `merge_full.py` (needs trimesh + networkx), which reads the hull mesh directly and merges it with the OpenSCAD export. The hull mesh is stored as a vertex soup with no shared vertices, so CGAL reads it as unclosed even though the two hulls are watertight once the duplicates are merged. Click either STL on GitHub for the 3D view.
- `merge_full.py` — the script that builds the full STL.

## License

MIT.
