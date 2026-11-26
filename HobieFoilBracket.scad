/*
   Hobie foil mounts - all dimensions in inches. Modelled for the PORT side; mirror for starboard.

   collar_bracket()  - outboard J-foil. Derived from HobieUBracketNoEars.scad: the legs still
                       straddle the pylon athwartships on the factory 1/2" bolt, but because the
                       pylon runs straight up through the frame corner fitting, the web can't go
                       over the top. It becomes a closed collar boxing the pylon below the fitting.
                       Local frame: origin = bolt centre, +X fwd, +Y outboard, +Z up.
   crossbar_clamp()  - inboard Z-foil. Split clamp on the front crossbar extrusion with the strut
                       socket hung underneath; foil lift goes into the frame, not the pylon bolt.
                       Local frame: origin = crossbar centre at the clamp station.

   Load path notes:
   - Collar: pitch/drag moment bears on the pylon's fore/aft faces instead of spinning the bracket
     on the bolt; flanged 5/8" shear bushings cut bolt bearing stress ~7x vs a bare bolt in 3/16".
     The roll moment still ends up in the pylon-to-hull joint - check how your pylon is fixed.
   - Clamp: 4 x 3/8" bolts through the flanges; pads keep aluminium off the extrusion.
   Material: 1/4" 6061-T6. Plastic prints are fit-check only.
*/

show_bracket_alone = true;     // hobie14_hydrofoils.scad sets this false
show_part          = "collar"; // "collar" | "clamp"
export_mm          = false;    // true: scale to mm for a slicer STL

// --- Pylon collar (J) ---
wall       = 0.25;   // was 0.1875
pylon_w    = 3.0;    // corner-fitting socket block, athwartships (2.75-3.0"; shim/rubber takes up the rest)
pylon_d    = 2.5;    // socket block fore-aft (from photos)
pad_t      = 0.0625; // bearing pad on every face
below_bolt = 1.5;    // your original leg length below the bolt; hangs over the exposed pylon
above_bolt = 0.8;    // stops under the elbow's rounded underside

bolt_d        = 0.5;
bolt_clear    = 0.02;  // gives your 0.52" bore
bush_od       = 0.625;
bush_flange_d = 0.875;
bush_flange_t = 0.0625;

// --- Strut socket (J) ---
strut_chord  = 6.0;
strut_t      = 0.15;   // NACA 0015
strut_offset = 7.62;   // socket centre outboard of the pylon; ~1" clear of the hull deck edge
socket_drop  = 3.0;    // socket extends below the collar (outboard of the hull) for a longer grip
socket_clear = 0.01;
clamp_d      = 0.375;  // 2 x 3/8" clamp bolts through the strut

// --- Crossbar clamp (Z) ---
tube_h         = 2.0;   // flattened-oval frame extrusion, measured height
tube_w         = 2.25;  // fore-aft width - assumed from photos, measure it
clamp_len      = 5.0;
clamp_flange   = 0.75;
clamp_bolt_d   = 0.375;
clamp_socket_h = 5.0;
clamp_sock_dx  = -5.0;  // socket sits aft of the crossbar so the strut clears the striker wire
clamp_sock_dz  = -2.6;  // socket top below crossbar centre; keeps the hanger under the trampoline edge

$fn = 48;

leg_in   = pylon_w/2 + pad_t;
leg_out  = leg_in + wall;
face_in  = pylon_d/2 + pad_t;
face_out = face_in + wall;
top_z    = above_bolt;
col_h    = below_bolt + above_bolt;
sock_bot = -below_bolt - socket_drop;
clamp_r  = [tube_w/2 + pad_t + wall, tube_h/2 + pad_t + wall];   // clamp outer half-extents (X, Z)

// NACA 4-digit, closed TE, cosine spacing; chord 0..1 along +x
function naca4(m, p, t, n = 40) =
    let(xs = [for (i = [0:n]) (1 - cos(180 * i / n)) / 2],
        pt = function(x, s)
            let(yt  = 5*t*(0.2969*sqrt(x) - 0.1260*x - 0.3516*x*x + 0.2843*x*x*x - 0.1036*x*x*x*x),
                yc  = p == 0 ? 0 : x < p ? m/(p*p)*(2*p*x - x*x) : m/((1-p)*(1-p))*((1-2*p) + 2*p*x - x*x),
                dyc = p == 0 ? 0 : x < p ? 2*m/(p*p)*(p - x)    : 2*m/((1-p)*(1-p))*(p - x),
                th  = atan(dyc))
            [x - s*yt*sin(th), yc + s*yt*cos(th)])
    concat([for (i = [n:-1:0]) pt(xs[i], 1)], [for (i = [1:n-1]) pt(xs[i], -1)]);

// 2D section: origin at quarter chord, +x aft, +y = lift side, LE raised by inc
module airfoil2d(chord, m, p, t, inc = 0)
    rotate(-inc) scale(chord) translate([-0.25, 0]) polygon(naca4(m, p, t));

module strut2d(d = 0) offset(delta = d) airfoil2d(strut_chord, 0, 0, strut_t);
module down_extrude(h) mirror([0, 0, 1]) mirror([1, 0, 0]) linear_extrude(h) children();
module tube2d(d = 0) scale([tube_w + d, tube_h + d]) circle(d = 1, $fn = 64);   // X-Z section

module collar_bracket() difference() {
    union() {
        difference() {   // collar
            translate([-face_out, -leg_out, -below_bolt]) cube([2*face_out, 2*leg_out, col_h]);
            translate([-face_in, -leg_in, -below_bolt - 1]) cube([2*face_in, 2*leg_in, col_h + 2]);
        }
        difference() {   // arm: inverted channel, open underneath for nut access
            translate([-face_out, leg_out - 0.01, -below_bolt]) cube([2*face_out, strut_offset - leg_out, col_h]);
            translate([-face_out + wall, leg_out - 1, -below_bolt - 1]) cube([2*face_out - 2*wall, strut_offset - leg_out, col_h]);
        }
        translate([0, strut_offset, sock_bot]) mirror([1, 0, 0])
            linear_extrude(top_z - sock_bot) offset(r = wall) strut2d();
        for (z = [-below_bolt, top_z - wall]) translate([0, 0, z]) linear_extrude(wall) {   // gussets
            polygon([[face_out, strut_offset - 2.5], [face_out, strut_offset - 0.25], [1.6, strut_offset - 0.25]]);
            polygon([[-face_out, leg_out], [-face_out, strut_offset - 0.25], [-4.0, strut_offset - 0.25]]);
        }
    }
    rotate([90, 0, 0]) cylinder(d = bush_od + 0.005, h = 2*leg_out + 0.5, center = true);
    translate([0, strut_offset, sock_bot - 1]) mirror([1, 0, 0]) linear_extrude(top_z - sock_bot + 2) strut2d(socket_clear);
    for (z = [sock_bot + 0.8, top_z - 0.8]) translate([0, strut_offset, z]) rotate([90, 0, 0]) cylinder(d = clamp_d, h = 3, center = true);
}

module collar_hardware() {
    color("Silver") rotate([90, 0, 0]) cylinder(d = bolt_d, h = 2*leg_out + 1.25, center = true);
    color("Goldenrod") for (m = [0, 1]) mirror([0, m, 0]) difference() {
        union() {
            translate([0, leg_in, 0]) rotate([-90, 0, 0]) cylinder(d = bush_od, h = wall);
            translate([0, leg_out, 0]) rotate([-90, 0, 0]) cylinder(d = bush_flange_d, h = bush_flange_t);
        }
        rotate([90, 0, 0]) cylinder(d = bolt_d + bolt_clear, h = 2*leg_out + 2, center = true);
    }
    color("Black") difference() {
        translate([-face_in, -leg_in, -below_bolt]) cube([2*face_in, 2*leg_in, col_h]);
        translate([-face_in + pad_t, -leg_in + pad_t, -below_bolt - 1]) cube([2*face_in - 2*pad_t, 2*leg_in - 2*pad_t, col_h + 2]);
        rotate([90, 0, 0]) cylinder(d = bolt_d + 0.1, h = 2*leg_out, center = true);
    }
}

// slope: crossbar arch angle at the clamp station (deg, rises inboard = -Y)
module clamp_shell(slope, l = clamp_len) rotate([-slope, 0, 0]) rotate([90, 0, 0]) linear_extrude(l, center = true) children();

module crossbar_clamp(slope = 0) {
    fx = clamp_r[0] + clamp_flange/2;
    difference() {
        union() {
            clamp_shell(slope) {
                tube2d(2*(pad_t + wall));
                square([2*(clamp_r[0] + clamp_flange), 0.75], center = true);
            }
            translate([clamp_sock_dx, 0, clamp_sock_dz]) down_extrude(clamp_socket_h) offset(r = wall) strut2d();
            hull() {   // hanger from the lower shell back to the socket
                rotate([-slope, 0, 0]) translate([-0.8*clamp_r[0], -clamp_len/2 + 0.5, -clamp_r[1]]) cube([1.6*clamp_r[0], clamp_len - 1, 0.2]);
                translate([clamp_sock_dx, 0, clamp_sock_dz - 0.5]) mirror([1, 0, 0]) linear_extrude(0.5) offset(r = wall) strut2d();
            }
        }
        clamp_shell(slope, clamp_len + 1) {
            tube2d(2*pad_t);
            square([2*(clamp_r[0] + clamp_flange) + 1, 0.06], center = true);   // split line
        }
        translate([clamp_sock_dx, 0, clamp_sock_dz - 0.5]) down_extrude(clamp_socket_h) strut2d(socket_clear);
        rotate([-slope, 0, 0]) for (x = [-fx, fx], y = [-1, 1] * clamp_len/3) translate([x, y, -1]) cylinder(d = clamp_bolt_d + 0.02, h = 2);
        for (z = [clamp_sock_dz - 1.3, clamp_sock_dz - clamp_socket_h + 1.0])
            translate([clamp_sock_dx, 0, z]) rotate([90, 0, 0]) cylinder(d = clamp_d, h = 3, center = true);
    }
}

module clamp_hardware(slope = 0) color("Black") clamp_shell(slope) difference() { tube2d(2*pad_t); tube2d(); }

if (show_bracket_alone) scale(export_mm ? 25.4 : 1) color("DimGray")
    if (show_part == "clamp") crossbar_clamp(); else collar_bracket();
