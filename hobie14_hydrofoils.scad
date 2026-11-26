/*
   Hobie 14 Hydrofoil Assembly - all dimensions in inches.
   Hulls/rig: hobie14_hulls.scad (generated from hobie14.scad with its low-poly frame removed).
   Frame: parametric below, from photos of the real boat. Mounts: HobieFoilBracket.scad.

   Boat frame: +X forward, +Y port, +Z up; Y=0 centreline, Z=0 at-rest waterline (395 lb).
   main_type "outboard_J"      : strut in a collar on the front corner-fitting block, panel runs up-outboard.
   main_type "inboard_Z"       : strut in a clamp on the front crossbar inboard of the hull; a diagonal
                                  runs down-inboard through the surface, then a horizontal tip.
   main_type "outboard_inward" : collar on the pylon bolt with an outrigger arm; strut hangs further
                                  outboard; panel angles inboard-and-up under the keel.  Note: the
                                  outboard y-force from this panel adds to the capsize load; dL_heel
                                  is understated unless the rig-heel moment is adjusted by F_y * arm.
   All three are surface-piercing; the rudders carry T-foil elevators on a sleeve over the blade tip.
*/

include <HobieFoilBracket.scad>
use <hobie14_hulls.scad>
show_bracket_alone = false;

view_mode      = "full_assembly";  // "full_assembly" | "mount_detail" | "foils_only"
main_type      = "outboard_J";     // "outboard_J" | "inboard_Z" | "outboard_inward"
export_part    = "";               // "mount" | "main_foil" | "rudder_tfoil" | "frame" (port side, boat frame)
rudder_angle   = 0;
show_waterline = true;

// --- Design targets ---
all_up_lbs = 395;
main_frac  = 0.70;   // weight on main foils (crew mid-tramp)
rho        = 1000;   // fresh water
crew_y     = 39;     // crew hiking position off centreline, for the windward-capsize check
sail_heel  = 2000;   // sail heeling moment to hold in flight, N*m (~700 N at ~10 ft)

// --- Hulls (measured from the mesh) ---
MESH_IN   = 167 / 1031;   // 1031 mesh units = 167" hull
mesh_cl_y = -46.15;
mesh_wl_z = -670;         // 395 lb waterline, 12.2" draft
keel_z    = -11.68;       // keel at the foil station
hull_cl_y = 38.82;
hull_in_y = 32.6;         // hull inner face at deck height
deck_z    = 4.6;

// --- Frame (photos + your measurements) ---
front_x   = 23.1;
rear_x    = -56.4;
boss_h    = 1.0;          // moulded deck boss around the pylon
pylon_od  = 2.5;          // exposed pylon between boss and corner fitting
block_bot = deck_z + 2.5; // corner-fitting socket block (the 1/2" bolt runs through it)
block_top = deck_z + 5.0;
tube_z    = block_top + tube_h / 2;
xb_arch   = 3.0;          // front crossbar rises toward the mast step
striker_drop = 9.0;       // striker casting below crossbar centre
bolt_pos  = [front_x, hull_cl_y, (block_bot + block_top) / 2];

// --- Main foils (NACA 4412 lifting segments, NACA 0015 strut) ---
lift_c     = 4.46;         // sized for 9.5 kn takeoff at J 30 deg (speed-sweep optimised)
main_sec   = [0.04, 0.4, 0.12];
main_alpha0 = -4.0;
main_inc   = 6.0;
ride_clear = 4.0;          // design keel clearance in flight
J_dihedral = 30;           // J 28-38 all score within 1%; 30 deg gives 119 N*m mount vs 415 at 35 and best chord/K_roll trade
J_len      = 31.2;         // natural_span = J_root_below/sin(30) + 6 = 25.2+6; keeps tip 6" above keel bottom
J_root_below_keel = 12.6;
Z_y        = hull_in_y - 1.55;  // strut just inboard of the hull
Z_kink_z   = -8;
Z_dihedral = 50;           // diagonal, down-inboard
Z_bottom_z = -26;
Z_tip      = 6;            // horizontal tip, inboard

// --- Outboard-inward (OI): collar on pylon bolt, long arm to outboard strut, panel angles inboard-and-up ---
OI_outrigger       = 18;    // outboard arm from pylon centreline to strut; collar arm must match
OI_dihedral        = 50;    // panel angle inboard-and-up (degrees)
OI_root_below_keel = 12.6;
OI_len             = 25;    // immersed panel span

// --- Rudder T-foil ---
rudder_y = 38.79; rudder_tip_z = -25.33; rudder_pivot_x = -75.81; rudder_blade_t = 0.535;
sleeve_c = 8.0; sleeve_t = 0.15; sleeve_h = 5.0; sleeve_le_x = -77.0; rud_ext = 4.0;
elev_span = 26; elev_c = 3.6; elev_t = 0.12; elev_inc = 4.5; rudder_sweep = 35;

// --- Derived ---
function xb_z(y)     = tube_z + xb_arch * (1 - (y / hull_cl_y) * (y / hull_cl_y));
function xb_slope(y) = atan(2 * xb_arch * y / (hull_cl_y * hull_cl_y));
isJ        = main_type == "outboard_J";
isOI       = main_type == "outboard_inward";
J_y        = hull_cl_y + strut_offset;
OI_y       = hull_cl_y + OI_outrigger;
OI_root    = keel_z - OI_root_below_keel;
mount_pos  = isJ || isOI ? bolt_pos : [front_x, Z_y, xb_z(Z_y)];
foil_x     = isJ || isOI ? front_x : front_x + clamp_sock_dx;
strut_top  = isJ || isOI ? bolt_pos[2] + top_z : xb_z(Z_y) + clamp_sock_dz - 0.5;
J_root     = keel_z - J_root_below_keel;
Z_dy       = (Z_kink_z - Z_bottom_z) / tan(Z_dihedral);
// foil polyline in (y, z): strut top, then lifting segments
pts = isJ  ? [[J_y, strut_top], [J_y, J_root], [J_y + J_len * cos(J_dihedral), J_root + J_len * sin(J_dihedral)]]
    : isOI ? [[OI_y, strut_top], [OI_y, OI_root], [OI_y - OI_len * cos(OI_dihedral), OI_root + OI_len * sin(OI_dihedral)]]
    :        [[Z_y, strut_top], [Z_y, Z_kink_z], [Z_y - Z_dy, Z_bottom_z], [Z_y - Z_dy - Z_tip, Z_bottom_z]];
sleeve_qc = sleeve_le_x - 0.25 * sleeve_c;
elev_z    = rudder_tip_z - rud_ext;

// --- Hydrodynamics (inches for geometry, SI for forces) ---
IN2M = 0.0254; KN = 0.514444; W = all_up_lbs * 4.44822;
function a3d(ar, e) = 0.105 / (1 + 0.105 * 57.2958 / (PI * e * ar));
function up_n(a, b) = let(d = (b - a) / norm(b - a)) (d[0] > 0 ? 1 : -1) * [-d[1], d[0]];   // lift normal, z>0
function imm(a, b, zw) = a[1] >= zw && b[1] >= zw ? 0 : a[1] <= zw && b[1] <= zw ? norm(b - a)
                       : norm(b - a) * (zw - min(a[1], b[1])) / abs(a[1] - b[1]);
function imm_mid(a, b, zw) = let(lo = a[1] < b[1] ? a : b, hi = a[1] < b[1] ? b : a,
                                 top = hi[1] <= zw ? hi : lo + (hi - lo) * (zw - lo[1]) / (hi[1] - lo[1])) (lo + top) / 2;
segs = [for (i = [1:len(pts) - 2]) [pts[i], pts[i + 1]]];
function A(zw, i) = lift_c * imm(segs[i][0], segs[i][1], zw);
function S_v(zw) = sum([for (i = [0:len(segs) - 1]) A(zw, i) * up_n(segs[i][0], segs[i][1])[1]]);
function S_y(zw) = sum([for (i = [0:len(segs) - 1]) A(zw, i) * up_n(segs[i][0], segs[i][1])[0]]);
function C(zw)   = sum([for (i = [0:len(segs) - 1]) A(zw, i) * up_n(segs[i][0], segs[i][1])[1] * imm_mid(segs[i][0], segs[i][1], zw)]) / S_v(zw);
function L_imm(zw) = sum([for (i = [0:len(segs) - 1]) imm(segs[i][0], segs[i][1], zw)]);
function sum(v, i = 0) = i == len(v) - 1 ? v[i] : v[i] + sum(v, i + 1);   // works for numbers and vectors
function solve(lo, hi, t, n = 40) = n == 0 ? (lo + hi) / 2 :
    let(m = (lo + hi) / 2) S_v(m) > t ? solve(lo, m, t, n - 1) : solve(m, hi, t, n - 1);

zw_to  = keel_z;                                        // hull just clear of the water
CL_m   = a3d(min(8, max(2, 2 * L_imm(zw_to) / lift_c)), 0.85) * (main_inc - main_alpha0);
S_to   = 2 * S_v(zw_to) * IN2M * IN2M;
V_to   = sqrt(2 * W * main_frac / (rho * S_to * CL_m));
V_fly  = 1.25 * V_to;
q_fly  = 0.5 * rho * V_fly * V_fly;
zw_fly = solve(min([for (p = pts) p[1]]), keel_z, W * main_frac / 2 / (q_fly * CL_m) / (IN2M * IN2M));
k_in   = (S_v(zw_fly + 0.5) - S_v(zw_fly - 0.5)) * IN2M * IN2M;      // m^2 of vertical area per inch
heave_pct = 100 * k_in / (S_v(zw_fly) * IN2M * IN2M);
y_L    = C(zw_fly)[0];
K_roll = 2 * q_fly * CL_m * k_in * y_L * (y_L * IN2M) * PI / 180;    // N*m per degree of heel
// limit load: one foil carries the whole main share x2; moment about the mount from the lift line
F_v    = 2 * W * main_frac;
F_y    = F_v * S_y(zw_fly) / S_v(zw_fly);
r      = C(zw_fly) - [mount_pos[1], mount_pos[2]];
M_mount = abs(r[0] * IN2M * F_v - r[1] * IN2M * F_y);
dL_heel = sail_heel / (2 * y_L * IN2M);                              // extra leeward-foil lift to hold sail_heel
beam   = 2 * max([for (p = pts) abs(p[0])]);
S_rud  = 2 * elev_span * elev_c * IN2M * IN2M;
CL_r   = a3d(elev_span / elev_c, 0.9) * elev_inc;
V_rud  = sqrt(2 * W * (1 - main_frac) / (rho * S_rud * CL_r));
lever  = foil_x - sleeve_qc;

echo(str("TYPE ", main_type, "  takeoff ", V_to / KN, " kn (rudders ", V_rud / KN, " kn); main area ", round(S_to / (IN2M*IN2M)),
         " in^2 vertical-effective, CL ", CL_m));
echo(str("FLIGHT @", V_fly / KN, " kn: keel ", keel_z - zw_fly, " in clear; heave response ", heave_pct, " % lift per inch"));
echo(str("ROLL  lift line +/-", y_L, " in; stiffness ", K_roll, " N*m/deg; leeward foil needs +", dL_heel,
         " N to hold ", sail_heel, " N*m; crew at ", crew_y, " in is ", crew_y - y_L, " in outside the foil"));
echo(str("MOUNT limit moment ", M_mount, " N*m about ", isJ || isOI ? "the pylon bolt" : "the crossbar clamp",
         "; beam over foils ", beam, " in; rest draft ", -min([for (p = pts) p[1]]), " in"));
echo(str("BALANCE  lever main->elevator ", lever, " in; CG ", (1 - main_frac) * lever, " in aft of the main foil"));
echo(str("SWEEP|", main_type, "|", V_to / KN, "|", keel_z - zw_fly, "|", heave_pct, "|", y_L, "|", K_roll, "|", dL_heel,
         "|", M_mount, "|", beam, "|", -min([for (p = pts) p[1]]), "|", round(S_to / (IN2M*IN2M))));

// --- Parts (port side, boat frame) ---
M_ELEV = [[-1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, 0], [0, 0, 0, 1]];

// one lifting segment a->b (y,z) at chordwise station x; section's lift side faces up_n
module lift_seg(a, b, ext = 0.4, k = 1) {
    n = up_n(a, b); d = [n[1], -n[0]];               // span direction that keeps the frame right-handed
    s = (b - a) * d > 0 ? a : b;
    multmatrix([[-1, 0, 0, foil_x], [0, n[0], d[0], s[0]], [0, n[1], d[1], s[1]], [0, 0, 0, 1]])
        translate([0, 0, -ext]) linear_extrude(norm(b - a) + 2 * ext) airfoil2d(lift_c * k, main_sec[0], main_sec[1], main_sec[2], main_inc);
}

module main_foil() color("DodgerBlue") {
    translate([foil_x, pts[0][0], pts[0][1]]) down_extrude(pts[0][1] - pts[1][1] + 0.4) strut2d();
    for (s = segs) lift_seg(s[0], s[1]);
    for (i = [1:len(pts) - 2]) hull() {   // joint fairings, shrunk 2% so no face coincides with a segment's
        if (i == 1) translate([foil_x, pts[1][0], pts[1][1] + 1]) down_extrude(1.3) strut2d(-0.02);
        else lift_seg(pts[i] + (pts[i - 1] - pts[i]) / norm(pts[i - 1] - pts[i]), pts[i], 0.15, 0.98);
        lift_seg(pts[i], pts[i] + (pts[i + 1] - pts[i]) / norm(pts[i + 1] - pts[i]), 0.15, 0.98);
    }
}

module rotate_about_pivot(a)
    translate([rudder_pivot_x, rudder_y, 0]) rotate([0, 0, a]) translate([-rudder_pivot_x, -rudder_y, 0]) children();

module rudder_tfoil() color("Orange") rotate_about_pivot(rudder_angle) {
    difference() {
        translate([sleeve_qc, rudder_y, rudder_tip_z + sleeve_h]) down_extrude(sleeve_h + rud_ext + 0.15)
            airfoil2d(sleeve_c, 0, 0, sleeve_t);
        translate([sleeve_le_x - 9, rudder_y - (rudder_blade_t + 0.06) / 2, rudder_tip_z - 0.1])
            cube([9 - 0.6, rudder_blade_t + 0.06, sleeve_h + 1.1]);
        for (dx = [-1.5, 1.5]) translate([sleeve_qc + dx, rudder_y, rudder_tip_z + 2.5])
            rotate([90, 0, 0]) cylinder(d = 0.3125, h = 3, center = true);
    }
    translate([sleeve_qc, rudder_y, elev_z]) multmatrix(M_ELEV)
        linear_extrude(elev_span, center = true) airfoil2d(elev_c, 0, 0, elev_t, elev_inc);
}

module mount(hw = true) color("OrangeRed")
    if (isJ || isOI) translate(bolt_pos) { collar_bracket(); if (hw) collar_hardware(); }
    else translate(mount_pos) { crossbar_clamp(xb_slope(Z_y)); if (hw) clamp_hardware(xb_slope(Z_y)); }

// --- Frame ---
module tube_x(len) rotate([0, 90, 0]) linear_extrude(len, center = true) scale([tube_h, tube_w]) circle(d = 1, $fn = 32);
module frame() {
    color("Silver") {
        for (i = [0:15]) let(y0 = -hull_cl_y + i * hull_cl_y / 8, y1 = y0 + hull_cl_y / 8)   // arched front crossbar
            hull() for (y = [y0, y1]) translate([front_x, y, xb_z(y)]) rotate([90, 0, 0]) linear_extrude(0.01, center = true) scale([tube_w, tube_h]) circle(d = 1, $fn = 32);
        translate([rear_x, 0, tube_z]) rotate([0, 0, 90]) tube_x(2 * hull_cl_y);
        for (s = [-1, 1]) translate([(front_x + rear_x) / 2, s * hull_cl_y, tube_z]) tube_x(front_x - rear_x);
        translate([front_x, 0, xb_z(0) - striker_drop]) cylinder(d = 1.0, h = striker_drop, $fn = 16);   // striker
        for (s = [-1, 1]) hull() {   // striker wires
            translate([front_x, s * (hull_cl_y - pylon_w / 2 - 0.4), block_top - 0.2]) sphere(d = 0.2, $fn = 8);
            translate([front_x, 0, xb_z(0) - striker_drop]) sphere(d = 0.2, $fn = 8);
        }
    }
    color("DarkGray") for (x = [front_x, rear_x], s = [-1, 1]) translate([x, s * hull_cl_y, 0]) {
        translate([-pylon_d / 2, -pylon_w / 2, block_bot]) cube([pylon_d, pylon_w, block_top - block_bot]);   // socket block
        hull() for (dy = [0, s * 1.6]) translate([0, dy, tube_z]) sphere(d = tube_h + 0.5, $fn = 32);       // elbow nose
        translate([0, 0, deck_z - 0.5]) cylinder(d = pylon_od, h = block_bot - deck_z + 0.6, $fn = 32);
        translate([0, 0, deck_z - 0.3]) cylinder(d1 = 6, d2 = pylon_od + 0.4, h = boss_h + 0.3, $fn = 32);    // deck boss
    }
    color("Black", 0.85) translate([rear_x + tube_w / 2 + 2, -hull_cl_y + tube_w / 2 + 2, tube_z - 0.03])
        cube([front_x - rear_x - tube_w - 4, 2 * hull_cl_y - tube_w - 4, 0.06]);   // laced trampoline
}

module boat() {
    color("White", 0.45) translate([0, -mesh_cl_y * MESH_IN, -mesh_wl_z * MESH_IN]) scale(MESH_IN) hulls_rig();
    frame();
}

module both_sides() { children(); mirror([0, 1, 0]) children(); }
module waterline() if (show_waterline) color("CornflowerBlue", 0.15) translate([-100, -80, -0.01]) cube([200, 160, 0.02]);

// --- Views ---
if (export_part == "mount")              mount(false);
else if (export_part == "main_foil")     main_foil();
else if (export_part == "rudder_tfoil")  rudder_tfoil();
else if (export_part == "frame")         frame();
else if (export_part == "none")          ;
else if (view_mode == "full_assembly") { boat(); waterline(); both_sides() { mount(); main_foil(); rudder_tfoil(); } }
else if (view_mode == "mount_detail")  translate(-mount_pos) {
    mount();
    color("DodgerBlue", 0.6) intersection() {
        main_foil();
        translate([foil_x - 6, pts[0][0] - 2, pts[0][1] - 8]) cube([12, 4, 9]);
    }
    %boat();
}
else if (view_mode == "foils_only") { both_sides() { mount(); main_foil(); rudder_tfoil(); } waterline(); }
