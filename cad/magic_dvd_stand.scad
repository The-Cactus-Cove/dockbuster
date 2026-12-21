// =====================================================================
//  Dockbuster DVD stand
//  - base:  Raspberry Pi 4/5 + official PoE HAT, ESP32 D1 Mini, 0.96" OLED
//  - top:   lid + leaning Amaray DVD-case cradle with PN532 reader in the
//           backrest
//
//  Units: mm.  Coordinates: X = left/right (0 = centre), Y = front(0)->back,
//  Z = up.  The front of the base and the front of the case lip are one
//  plane leaning back by `lean` degrees.
//
//  Export a part:
//    openscad -D 'part="base"' -D pi_model=4 -o base_pi4.stl magic_dvd_stand.scad
//  part = assembly | base | top | tray | pin | oled_bracket | grommet | foot | fit_test
// =====================================================================

part     = "assembly";
pi_model = 4;          // 4 or 5 - only moves the Ethernet opening
show_case = true;      // assembly view: show DVD case
show_top  = true;      // assembly view: show top part (lid + stand)
show_dummies = true;   // assembly view: show electronics dummies
check    = "";         // collision checks (see check.sh)
explode  = 0;          // assembly view: lift the top part by this much
cut_x    = 999;        // assembly view: remove everything with X > cut_x

$fn = 48;
eps = 0.01;

// ---------------- general ----------------
lean     = 15;         // case lean back from vertical, also front slope
W        = 150;        // base width  (X)
D        = 129;        // base depth  (Y)
H        = 42;         // base height (Z) - lid sits on top of this
wall     = 2.5;
floor_t  = 2.4;
corner_r = 5;
lid_t    = 3.5;

// heat-set inserts / screws
m3_insert_d   = 4.0;   // hole for M3 heat-set insert
m3_insert_len = 6.0;
m25_insert_d  = 3.6;   // hole for M2.5 heat-set insert
m25_insert_len= 4.5;
m25_tap_d     = 2.2;   // M2.5 self-tapping into plastic
m3_clear_d    = 3.4;

// ---------------- Raspberry Pi ----------------
// Pi lies with its long axis front->back, USB/Ethernet end at the back,
// HDMI edge facing +X (towards the centre of the base).
pi_x_hdmi = -9;        // world X of the Pi's HDMI edge
pi_y0     = 21;        // world Y of the Pi's SD-card end
boss_h    = 6;         // standoff height above floor
pcb_t     = 1.4;
pi_z      = floor_t + boss_h;           // underside of Pi PCB
hat_env   = (pi_model == 5) ? 25 : 16.5;   // Pi top surface -> top of PoE HAT (Pi 4: measured; Pi 5: allowance)
hat_margin= 5;         // extra headroom above the HAT
pi_holes  = [[3.5,3.5],[61.5,3.5],[3.5,52.5],[61.5,52.5]];
hdmi0_px  = 26;        // HDMI0 position along the Pi edge (same on Pi 4/5)
eth_py    = (pi_model == 5) ? 10.2 : 45.75;
function pi_w(px,py) = [pi_x_hdmi - py, pi_y0 + px];   // Pi coords -> world XY
eth_x     = pi_w(85, eth_py)[0];
port_gap  = 18;        // Pi port faces -> inside of rear wall (room for right-angle USB plug)

assert(pi_z + pcb_t + hat_env + hat_margin <= H - 1, "base too low for HAT");
assert(pi_y0 + 87.5 + port_gap <= D - wall, "base too shallow for ports");

// ---------------- HDMI strain relief ----------------
hdmi_x      = 28;      // where the cable leaves the rear wall
hdmi_cable_d= 5;
grom_hole_d = 4.4;     // TPU grommet bore (squeezes 5 mm cable)
notch_w     = 10.4;
notch_z     = 30;      // bottom of notch in rear wall
grom_hz     = 36;      // cable centre height

// ---------------- ESP32 D1 mini ----------------
esp_l = 39; esp_w = 31; esp_tol = 0.3; esp_pcb = 1.6;
esp_L = esp_l + 2*esp_tol;  esp_W = esp_w + 2*esp_tol;
esp_z = floor_t + 4;   // underside of ESP32 PCB
hook_t = 1.4;
esp_cx = W/2 - wall - 1.5 - hook_t - esp_W/2;
esp_cy = 46;

// ---------------- OLED ----------------
oled_zc = 22;                          // height of OLED centre on the front face
oled_v  = oled_zc / cos(lean);         // ...measured along the sloped face
oled_frame_face = 6.2;                 // depth (from outside face) of bracket seat
oled_win_w = 24; oled_win_h = 13.5; oled_win_dv = 2.0;  // window centre above the PCB centre

// ---------------- DVD stand ----------------
case_w = 135; case_h = 190; case_t = 14;
seat_clear = 1.5;                      // case thickness clearance at the lip
lip_t   = 3;   lip_h = 8;
lip_front = case_t + seat_clear + lip_t;   // t of lip front face
Zq = H + lid_t + 5;                    // seat back corner height
Yq = (lip_front + Zq*sin(lean)) / cos(lean);  // makes lip front coplanar w/ base front
seat_w  = 125;
Wb = 92;  Tb = 28;  Sb = 160;          // backrest width, depth, height (along slope)
fw = 1.6;  bw = 2.4;                   // backrest front wall (reader side) / back wall
ch_w = 84;                             // reader channel width (board + sideways I2C jumper plugs)
roof_z0 = 128;                         // channel roof starts (s)
// Roof ridge runs along X. Slopes are 45 deg from vertical when printed (the
// channel itself leans by `lean`), so no supports are needed.
roof_h  = (Tb-fw-bw) / (tan(45-lean) + tan(45+lean));
roof_ry = fw + roof_h*tan(45-lean);

// PN532 tray. The component side faces the DVD case; the right-angle headers
// are on the other side of the board and point down (8-pin) and to +X (4-pin).
pn_w = 42.8; pn_h = 40.65; pn_tol = 0.25; pn_pcb = 1.6;
pn_holes = [[6.3, pn_h-6.0], [pn_w-6.0, 6.3]];   // seen from the component side, 8-pin edge down
pn_front = 3.4;                           // room for parts on the component side (DIP switch)
tray_wall = 1.4;
tray_w = ch_w - 0.9;
tray_h = pn_h + 2*pn_tol + 2*tray_wall;
tray_floor = 1.6; tray_rim = 5.0;         // rim = room for headers + jumper plugs behind the board
tray_d = tray_floor + tray_rim + pn_pcb + pn_front;
tray_side = 5;                            // full-depth strips that run on the rails
peg_d = 2.7;                              // locating pegs for the board's mounting holes
tray_gap = 0.6;                           // tray to front wall
tray_back_y = fw + tray_gap + tray_d;     // local depth of tray floor back face
rail_y = tray_back_y + 0.4;
pin_d = 3.0; pin_hole_d = 3.2;
pin_in = 6;                               // how far each pin reaches into the channel
pin_len = (Wb-ch_w)/2 + pin_in;
pin_y = fw + tray_gap + tray_d/2;         // depth of pin row
reader_centres = [85, 90, 95, 100, 105];  // reader centre options along the case (s)
reader_default = 95;                      // case centre
function pin_s(sc) = sc - (tray_wall + pn_tol + pn_h/2) - pin_d/2;

// ===================================================================
//  helpers
// ===================================================================
function P(s,t) = [Yq + s*sin(lean) - t*cos(lean), Zq + s*cos(lean) + t*sin(lean)];

module rrect(w, d, r) { translate([-w/2,0]) offset(r) offset(-r) square([w,d]); }

// everything behind the sloped front plane, shifted back by `off` (normal)
module front_half(off=0) { rotate([-lean,0,0]) translate([-500, off, -500]) cube(1000); }

// stand frame: x = X, y = depth into backrest (= -t), z = s (up the backrest)
module sf() { translate([0,Yq,Zq]) rotate([-lean,0,0]) children(); }
// OLED frame: x = u, y = depth into base from front face, z = v (up the face)
module oled_xf() { rotate([-lean,0,0]) translate([0,0,oled_v]) children(); }
module pi_xf() { translate([pi_x_hdmi, pi_y0, pi_z]) rotate([0,0,90]) children(); }

post_pos = [ for (sx=[-1,1]) for (y=[H*tan(lean) + wall/cos(lean) + 3.5, D - wall - 3])
             [sx*(W/2 - wall - 3), y] ];

// ===================================================================
//  BASE
// ===================================================================
module base_outer() {
    intersection() { linear_extrude(H) rrect(W, D, corner_r); front_half(0); }
}
module base_cavity() {
    intersection() {
        translate([0,-20,floor_t]) linear_extrude(H) rrect(W-2*wall, D-wall+20, corner_r-wall);
        front_half(wall);
    }
}

module posts()      { for (p=post_pos) translate([p[0],p[1],0]) cylinder(d=8, h=H); }
module post_holes() {
    for (p=post_pos) translate([p[0],p[1],0]) {
        translate([0,0,H-m3_insert_len]) cylinder(d=m3_insert_d, h=m3_insert_len+1);
        translate([0,0,H-m3_insert_len-4]) cylinder(d=2.5, h=5);
    }
}

module pi_bosses() { for (h=pi_holes) let(p=pi_w(h[0],h[1])) translate([p[0],p[1],0]) cylinder(d=6.5, h=pi_z); }
module pi_boss_holes() {
    for (h=pi_holes) let(p=pi_w(h[0],h[1])) translate([p[0],p[1],0]) {
        translate([0,0,pi_z-m25_insert_len]) cylinder(d=m25_insert_d, h=m25_insert_len+1);
        translate([0,0,-1]) cylinder(d=2.8, h=pi_z+2);
        translate([0,0,-1]) cylinder(d=5.5, h=1+2.5);        // screw head from below
    }
}

// extended down along the wall to the floor so it never overhangs when printing
// (clipped by base_outer)
module oled_frame() { oled_xf() translate([-20, wall-0.5, -45]) cube([40, oled_frame_face-wall+0.5, 62]); }
module oled_cuts() {
    oled_xf() {
        // window + outward chamfer
        translate([-oled_win_w/2, -1, oled_win_dv-oled_win_h/2]) cube([oled_win_w, wall+2, oled_win_h]);
        hull() {
            translate([-oled_win_w/2, 1.4, oled_win_dv-oled_win_h/2]) cube([oled_win_w, 0.1, oled_win_h]);
            translate([-oled_win_w/2-1.6, -0.1, oled_win_dv-oled_win_h/2-1.6]) cube([oled_win_w+3.2, 0.1, oled_win_h+3.2]);
        }
        translate([-14, wall-eps, -10.6]) cube([28, 4.8-wall+eps, 21.2]);         // glass
        translate([-6.5,  wall-eps,   8.0]) cube([13, 4.8-wall+eps, 7]);        // header solder stubs
        translate([-14, 4.7, -14.4])        cube([28, 5, 28.8]);                // PCB pocket
        translate([-6,    wall-eps, -15.4]) cube([12, 5, 5.5]);                 // display flex
        for (s=[-1,1]) translate([s*17, 1.0, 0]) rotate([-90,0,0]) cylinder(d=m25_tap_d, h=10);
    }
}

module esp_hook(sx) {
    zt = esp_z + esp_pcb + 0.1;     // underside of the lip
    // profile in (x outward from board edge, z) extruded along Y
    translate([sx*esp_W/2, 2, 0]) rotate([90,0,0]) linear_extrude(4)
        polygon(sx > 0
            ? [[0,0],[hook_t,0],[hook_t,zt+1.8],[0,zt+1.8],[-0.9,zt+0.8],[-0.9,zt],[0,zt]]
            : [[0,0],[-hook_t,0],[-hook_t,zt+1.8],[0,zt+1.8],[0.9,zt+0.8],[0.9,zt],[0,zt]]);
}
module esp_cradle() {
    translate([esp_cx, esp_cy, 0]) {
        for (sy=[-1,1]) translate([-esp_W/2, sy>0 ? esp_L/2-3 : -esp_L/2, 0]) cube([esp_W, 3, esp_z]);
        translate([-esp_W/2, -esp_L/2-1.4, 0]) cube([esp_W, 1.4, esp_z+esp_pcb+1.0]);      // antenna-end stop
        for (sx=[-1,1]) translate([sx>0 ? esp_W/2-5 : -esp_W/2, esp_L/2, 0])               // USB-end corner stops
            cube([5, 1.4, esp_z+esp_pcb+1.0]);
        // USB-end hooks sit 12 mm in: the board has a notch beside the reset button
        for (sx=[-1,1], y=[-(esp_L/2-6), esp_L/2-12]) translate([0, y, 0]) esp_hook(sx);
    }
}

module zip_anchor() { translate([hdmi_x-6, D-wall-6, 0]) cube([12, 6.5, 27]); }
module zip_tunnel() { translate([hdmi_x-10, D-wall-3.6, 20]) cube([20, 2.4, 5.5]); }

module rear_cuts() {
    // Ethernet (sized so the RJ45 plug + boot passes through)
    translate([eth_x-10, D-wall-1, pi_z+pcb_t-1.5]) cube([20, wall+2, 17]);
    // HDMI strain-relief notch (TPU grommet sits in it, lid clamps it)
    translate([hdmi_x-notch_w/2, D-wall-1, notch_z]) cube([notch_w, wall+2, H]);
}
module side_vents() {
    for (sx=[-1,1], y=[34:6:100]) translate([sx*(W/2-wall/2)-(wall+2)/2, y, 13]) cube([wall+2, 2.6, 20]);
}
module floor_vents() { for (x=[-58:6:-16]) translate([x-1.3, 30, -1]) cube([2.6, 48, floor_t+2]); }
foot_pos = [[-62,10],[62,10],[-62,119],[62,119]];
module foot_holes() { for (p=foot_pos) translate([p[0],p[1],-1]) cylinder(d=5.0, h=floor_t+2); }

module base() {
    difference() {
        union() {
            difference() { base_outer(); base_cavity(); }
            intersection() {
                base_outer();
                union() { posts(); pi_bosses(); oled_frame(); esp_cradle(); zip_anchor(); }
            }
        }
        post_holes(); pi_boss_holes(); oled_cuts(); rear_cuts(); zip_tunnel();
        side_vents(); floor_vents(); foot_holes();
    }
}

// Two small pieces cut straight out of the base: the OLED pocket and the ESP32 cradle
module fit_test() {
    intersection() {
        base();
        union() {
            translate([-22, -1, -1]) cube([44, 21, H+2]);
            translate([esp_cx-esp_W/2-3, esp_cy-esp_L/2-3, -1]) cube([esp_W+5, esp_L+6, 16]);
        }
    }
}

// ===================================================================
//  TOP  (lid + seat + backrest)
// ===================================================================
module lid() { intersection() { translate([0,0,H]) linear_extrude(lid_t) rrect(W, D, corner_r); front_half(0); } }

module seat() {
    s0 = (H - Zq - lip_front*sin(lean)) / cos(lean);
    pts = [ P(s0,lip_front), P(lip_h,lip_front), P(lip_h,case_t+seat_clear),
            P(0,case_t+seat_clear), P(0,0), P(0,-Tb), [P(0,-Tb)[0], H] ];
    rotate([90,0,90]) linear_extrude(seat_w, center=true) polygon(pts);
}
module backrest() {
    r = 4;
    sf() hull() {
        translate([-Wb/2, 0, -25]) cube([Wb, Tb, 1]);
        for (y=[r, Tb-r]) translate([-Wb/2, y, Sb-r]) rotate([0,90,0]) cylinder(r=r, h=Wb);
    }
}
module channel() {
    sf() {
        translate([-ch_w/2, fw, -45]) cube([ch_w, Tb-fw-bw, roof_z0+45]);
        translate([-ch_w/2, 0, 0]) rotate([90,0,90]) linear_extrude(ch_w)
            polygon([[fw, roof_z0-eps], [Tb-bw, roof_z0-eps], [roof_ry+0.4, roof_z0+roof_h], [roof_ry-0.4, roof_z0+roof_h]]);
    }
}
module rails() {
    sf() for (sx=[-1,1]) translate([sx>0 ? ch_w/2-2 : -ch_w/2-0.2, rail_y, -30]) cube([2.2, 2, roof_z0+30-3]);
}
module pin_holes() {
    sf() for (sc=reader_centres) translate([-Wb, pin_y, pin_s(sc)]) rotate([0,90,0]) cylinder(d=pin_hole_d, h=2*Wb);
}
module lid_holes() {
    for (p=post_pos) translate([p[0],p[1],0]) {
        translate([0,0,H-1]) cylinder(d=m3_clear_d, h=lid_t+2);
        translate([0,0,H+lid_t-2]) cylinder(d=6.5, h=5);
    }
    for (x=[-58:6:-16]) translate([x-1.3, 66, H-1]) cube([2.6, 52, lid_t+2]);
}

module top() {
    difference() {
        intersection() {
            translate([-500,-500,H]) cube(1000);
            union() {
                difference() { union() { lid(); seat(); backrest(); } channel(); pin_holes(); }
                rails();
            }
        }
        lid_holes();
    }
}

// ===================================================================
//  small parts (modelled in print orientation)
// ===================================================================
module tray() {
    x0 = -pn_w/2; y0 = tray_wall + pn_tol;                    // board's lower-left corner
    pw = pn_w + 2*pn_tol; ph = pn_h + 2*pn_tol;
    zb = tray_floor + tray_rim;                               // underside of the board
    difference() {
        union() {
            translate([-tray_w/2,0,0]) cube([tray_w, tray_h, tray_floor]);
            for (x=[-tray_w/2, tray_w/2-tray_side]) translate([x,0,0]) cube([tray_side, tray_h, tray_d]);
            difference() {                                    // wall around the board, with a ledge under it
                translate([-pw/2-tray_wall, 0, 0]) cube([pw+2*tray_wall, tray_h, zb+pn_pcb]);
                translate([-pw/2, tray_wall, zb]) cube([pw, ph, 20]);
                translate([-pw/2+1.2, tray_wall+1.2, tray_floor]) cube([pw-2.4, ph-2.4, 20]);
            }
        }
        translate([x0+4, -1, tray_floor]) cube([28.5, 8, 20]);               // 8-pin header, points down
        translate([pw/2-6, y0+12, tray_floor]) cube([10, 21, 20]);           // 4-pin header, points to +X
        translate([-12, 11, -1]) cube([24, 24, 20]);                         // lighten
        for (sx=[-1,1]) translate([sx*30-5.5, 6, -1]) cube([11, tray_h-12, 20]);
    }
    for (h=pn_holes) translate([x0+h[0], y0+h[1], 0]) {       // board posts + pegs
        cylinder(d=6, h=zb);
        cylinder(d=peg_d, h=zb+pn_pcb+1.6);
    }
}
module pin() {       // two needed, one from each side
    intersection() {
        union() { rotate([0,90,0]) cylinder(d=pin_d, h=pin_len); translate([-1.6,0,0]) rotate([0,90,0]) cylinder(d=6, h=1.6); }
        translate([-5,-5,-pin_d/2+0.3]) cube([pin_len+20, 10, 10]);
    }
}
module oled_bracket() {
    difference() {
        translate([-20,-17,0]) cube([40, 34, 3]);
        translate([-9, -14.4, -1]) cube([18, 40, 5]);
        for (s=[-1,1]) translate([s*17, 0, -1]) cylinder(d=2.8, h=5);
    }
}
module grommet() {     // modelled in world position (Y = through the rear wall)
    ht = H - notch_z - 0.2;
    hz = grom_hz - notch_z - 0.2;
    module prof(w) {   // cable's-eye profile: X across, Z up
        difference() {
            translate([-w/2, 0]) square([w, ht]);
            translate([0, hz]) circle(d=grom_hole_d);
            translate([-0.35, hz]) square([0.7, ht]);
        }
    }
    module layer(w, y0, y1) { translate([0, y1, 0]) rotate([90,0,0]) linear_extrude(y1-y0) prof(w); }
    layer(notch_w-0.4, -0.5, wall+0.5);       // web, sits in the notch
    layer(16, -1.6, -0.1);                     // inside flange
    layer(16, wall+0.1, wall+1.6);             // outside flange
}
module grommet_world() { translate([hdmi_x, D-wall, notch_z+0.2]) grommet(); }
module foot() {
    cylinder(d=14, h=2.5);
    translate([0,0,2.5-eps]) cylinder(d=5.3, h=2.2);
}

// ===================================================================
//  dummy components (for the assembly view and collision checks)
// ===================================================================
module pi_dummy() {
    pi_xf() {
        cube([85, 56, pcb_t]);
        translate([0,0,pcb_t]) cube([65, 56.5, hat_env]);                       // PoE HAT envelope
        if (pi_model == 4) {
            translate([65, 37.75, pcb_t]) cube([22.5, 16, 13.5]);                 // RJ45
            for (py=[9,27]) translate([70, py-6.55, pcb_t]) cube([17.1, 13.1, 16]);  // USB
        } else {
            translate([65, 2.2, pcb_t]) cube([22.5, 16, 13.5]);
            for (py=[29.1,47]) translate([70, py-6.55, pcb_t]) cube([17.1, 13.1, 16]);
        }
    }
}
module plug_dummies() {
    pi_xf() {
        translate([hdmi0_px-5.75, -28, pcb_t]) cube([11.5, 28, 8]);              // micro-HDMI plug
        translate([87.1, (pi_model==4 ? 9 : 29.1)-6.55, pcb_t]) cube([14, 13.1, 8]);   // right-angle USB-A
        translate([87.5, eth_py-6, pcb_t+1]) cube([30, 12, 12]);                 // RJ45 plug + boot
    }
}
module esp_dummy() {
    translate([esp_cx, esp_cy, esp_z]) {
        translate([-esp_w/2, -esp_l/2, 0]) cube([esp_w, esp_l, esp_pcb]);
        translate([-9, -esp_l/2, esp_pcb]) cube([18, 25.5, 3.2]);                 // module
        translate([-4.5, esp_l/2-6, esp_pcb]) cube([9, 7.5, 3.3]);                // USB-C socket
        translate([-6, esp_l/2+1.5, esp_pcb-2]) cube([12, 25, 7]);                // USB-C plug
        for (sx=[-1,1]) translate([sx*11.43-1.3, -esp_l/2+4, 0]) {               // pin headers
            translate([0, 0, -2.5]) cube([2.6, 26, 2.5]);                         // solder tails
            translate([0, 0, esp_pcb]) cube([2.6, 26, 16.5+8]);                   // jumper housings + wire bend
        }
    }
}
module oled_dummy() {
    oled_xf() {
        translate([-13.65, 4.8, -14]) cube([27.3, 1.4, 28]);                 // PCB
        translate([-13.35, 2.7, -9.65]) cube([26.7, 2.1, 19.3]);                 // glass
        translate([-5.1, 6.2, 10]) cube([10.2, 16.5, 2.5]);                       // header + jumper housings
        translate([-5.1, 22.7, 10]) cube([10.2, 6, 2.5]);                         // wire bend
    }
}
module oled_bracket_world() { oled_xf() multmatrix([[1,0,0,0],[0,0,1,oled_frame_face],[0,1,0,0]]) oled_bracket(); }
module tray_world(sc=reader_default) {
    sf() translate([0, tray_back_y, pin_s(sc)+pin_d/2]) rotate([90,0,0]) children();
}
module pn532_dummy() {   // in tray print coordinates
    zb = tray_floor + tray_rim;
    translate([-pn_w/2, tray_wall+pn_tol, zb]) {
        difference() {
            cube([pn_w, pn_h, pn_pcb]);
            for (h=pn_holes) translate([h[0], h[1], -1]) cylinder(d=3.0, h=5);
        }
        translate([8, 8, pn_pcb]) cube([28, 26, 2.5]);                       // components
        translate([9.2, -12, -4]) cube([20.4, 17, 3.9]);                      // 8-pin header + jumper housings
        translate([pn_w-5, 17, -4]) cube([17, 10.5, 3.9]);                    // 4-pin header + jumper housings
    }
}
module pin_world(sc=reader_default) {
    for (m=[0,1]) mirror([m,0,0]) sf() translate([-Wb/2, pin_y, pin_s(sc)]) rotate([90,0,0]) pin();
}
module case_dummy() { sf() translate([-case_w/2, -case_t, 0]) cube([case_w, case_t, case_h]); }

module assembly_i(i) {
    if (i==0) color("dimgray") base();
    translate([0,0,explode]) { if (i==1 && show_top) color("silver") top(); }
    if (i==2 && show_dummies) color("green") pi_dummy();
    if (i==3 && show_dummies) color("gold") plug_dummies();
    if (i==4 && show_dummies) color("navy") esp_dummy();
    if (i==5 && show_dummies) color("white") oled_dummy();
    if (i==6 && show_dummies) color("orange") oled_bracket_world();
    translate([0,0,explode]) { if (i==7) color("orange") tray_world() tray(); }
    translate([0,0,explode]) { if (i==8 && show_dummies) color("red") tray_world() pn532_dummy(); }
    translate([0,0,explode]) { if (i==9) color("orange") pin_world(); }
    if (i==10) color("black") grommet_world();
    translate([0,0,explode]) { if (i==11 && show_case) color("royalblue") case_dummy(); }
}
module assembly() { for (i=[0:11]) assembly_i(i); }

// ===================================================================
if (check == "base_vs_parts")
    intersection() { base(); union() { pi_dummy(); plug_dummies(); esp_dummy(); oled_dummy(); oled_bracket_world(); } }
else if (check == "top_vs_parts")
    intersection() { top(); union() { case_dummy(); tray_world() tray(); tray_world() pn532_dummy(); pi_dummy(); } }
else if (check == "top_vs_base")
    intersection() { top(); translate([0,0,-eps]) base(); }
else if (check == "top_vs_grommet")
    intersection() { translate([0,0,eps]) top(); grommet_world(); }
else if (check == "base_vs_grommet")
    intersection() { base(); grommet_world(); }
else if (check == "parts_vs_parts")
    union() {
        intersection() { union() { pi_dummy(); plug_dummies(); } union() { esp_dummy(); oled_dummy(); oled_bracket_world(); } }
        intersection() { esp_dummy(); union() { oled_dummy(); oled_bracket_world(); } }
    }
else if (check == "tray_vs_parts")
    intersection() { tray(); pn532_dummy(); }
else if (check == "pins_vs_parts")
    intersection() { pin_world(); union() { top(); tray_world() tray(); tray_world() pn532_dummy(); } }
else if (check == "tray_hi")
    intersection() { top(); tray_world(reader_centres[len(reader_centres)-1]) tray(); }
else if (check == "tray_lo")
    intersection() { top(); tray_world(reader_centres[0]) tray(); }
else if (part == "assembly") {
    if (cut_x < 999) for (i=[0:11]) intersection() { translate([cut_x-2000,-1000,-1000]) cube(2000); assembly_i(i); }
    else assembly();
}
else if (part == "base") base();
else if (part == "top") translate([0,0,-H]) top();     // lid face down on the bed
else if (part == "tray") tray();
else if (part == "pin") translate([0,0,pin_d/2-0.3]) pin();
else if (part == "oled_bracket") oled_bracket();
else if (part == "grommet") rotate([90,0,0]) translate([0,1.6,0]) grommet();
else if (part == "foot") foot();
else if (part == "fit_test") fit_test();
