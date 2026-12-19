// FlatFlap V2 - Parametric Assembly
// All dimensions in mm

/* [Motion Testing] */

Lid_Angle = 0; // [0:0.1:180]

/* [Component Visibility] */

Show_Mount_Base = true;

Show_Cover = true;

Show_Servo = true;

Show_Right_Arm = true;

Show_Left_Arm = true;

Show_Servo_Box_Top = true;

Show_EL_Wire_Clip = true;

/* [Telescope] */

// Outside diameter of the telescope tube (mm).
ota_diameter = 100; // 0.01
// Thickness of the telescope tube wall at its opening (mm).
ota_wall_thickness = 3.5; // 0.01

/* [Mount Body] */

// Height of the interface mount (mm).
mount_height = 25; // 0.01
// Wall thickness of the mount body (mm).
mount_wall_thickness = 6.5; // 0.01
// Additional bore for fit adjustment; half this amount per side (mm).
mount_clearance = 0; // 0.01

/* [Telescope Stop Shelf] */

// Distance the stop shelf protrudes inward from the bore (mm).
shelf_width = 2; // 0.01
// Distance the telescope tube enters the mount before reaching the stop shelf (mm).
ota_insertion_depth = 15; // 0.01

/* [Servo Position] */

// Distance from the cover outer edge to the servo rotation axis (mm).
servo_axis_above_cover = 35; // 0.01
// Distance from the closed cover front face to the servo rotation axis (mm).
servo_axis_forward = 5; // 0.01

/* [Servo Box] */

// Minimum distance from driven-side outside face to passive-side inside face (mm).
servo_box_min_span = 30; // 0.01
// External box X width as a fraction of the circular cover diameter.
servo_box_width_ratio = 0.30; // 0.01

// Distance from driven-side outside wall to outer face of servo horn (mm).
servo_horn_offset = 21; // 0.01
// Cover arm thickness along the X axis (mm).
cover_arm_x_width = 11.5; // 0.01

/* [Passive Bearing] */

// Bearing outside diameter (mm).
bearing_diameter = 11; // 0.01
// Bearing axial thickness (mm).
bearing_thickness = 4; // 0.01
// Bearing bore diameter (mm).
bearing_inner_diameter = 5; // 0.01
// Diametral interference for press fit (mm).
bearing_interference = 0.10; // 0.01
/* [Clamp Hardware] */

// Nominal metric size of the clamp socket-head bolt and matching hex nut.
clamp_bolt_size = 4; // [3:M3, 4:M4, 5:M5, 6:M6]

// Uncompressed gap between the clamp halves (mm). Adjust for clamping travel and foam insert thickness.
clamp_gap = 4; // 0.01

/* [Hidden] */

// Entry chamfer depth (mm).
bearing_chamfer = 0.5;
// Axial thickness of bearing seat (mm).
bearing_seat_thickness = 1.5;
// Radial material surrounding bearing pocket (mm).
bearing_boss_wall = 2;
// Radial clearance around bearing inner race (mm).
bearing_race_clearance = 1;


// Fixed registration groove geometry
groove_width = 4;
groove_depth = 3;
groove_offset = 1.5;
groove_chamfer = 0.5;

// Fixed edge chamfer geometry
edge_chamfer = 0.5;
shelf_chamfer = 0.5;
chamfer_steps = 10;

// Clamp geometry grows only when larger hardware requires it.
clamp_growth = max(0, clamp_bolt_size - 4);

clamp_extension = 5.5 + 2.5*clamp_growth;
clamp_width = 44 + 8*clamp_growth;
clamp_end_width = 27 + 6*clamp_growth;
clamp_shoulder_height = 10 + 2.5*clamp_growth;
clamp_corner_width = 0.8;
clamp_corner_height = 0.4;
clamp_body_overlap = 3;
slot_entrance_chamfer = 0.5;

// Standard socket-head cap screw and hex nut dimensions.
// Rows: nominal size, head diameter, head height, nut AF, nut thickness.
hardware_table = [[3,5.5,3,5.5,2.4], [4,7,4,7,3.2],
                  [5,8.5,5,8,4], [6,10,6,10,5]];
hardware_spec = hardware_table[clamp_bolt_size-3];
bolt_diameter = clamp_bolt_size + 0.4;
bolt_head_diameter = hardware_spec[1] + 0.4;
bolt_head_recess_depth = hardware_spec[2] + 3.25;
nut_width = hardware_spec[3] + 0.5;
nut_recess_depth = hardware_spec[4] + 2.6;
bolt_bottom_offset = 5 + 1.5*clamp_growth;

/* [Cover] */

// Thickness of the solid lid floor (mm).
cover_floor_thickness = 4; // 0.01
// Depth of the lid cavity measured from its seating face (mm).
cover_bowl_depth = 7; // 0.01

// Radial clearance on each side of the registration ring (mm).
ring_side_clearance = 0.5; // 0.01
// Clearance between the registration ring tip and groove bottom (mm).
ring_axial_clearance = 0; // 0.01

/* [Cover Arm Mounting] */

// Nominal arm mounting screw size.
arm_screw_size = 2; // [2:M2, 3:M3]
// Mounting hole offset from lid Y=0 (mm).
arm_y_offset = 10; // 0.01
// Total arm mounting adjustment along Y (mm), centered on nominal holes.
arm_y_travel = 4; // 0.01
// Heat-set insert pocket diameter (mm).
insert_hole_diameter = 3; // 0.01
// Heat-set insert pocket depth (mm).
insert_hole_depth = 3; // 0.01
// Gap between passive wall and passive arm (mm).
passive_arm_gap = 0.5; // 0.01

/* [Rendering] */

// Number of segments used to approximate full circles.
$fn = 360;

/* [Hidden] */

cover_ring_rounding = 1;
e = 0.02;


// ========================================
// DERIVED DIMENSIONS
// ========================================

H = mount_height;

bore_radius =
    (ota_diameter + mount_clearance) / 2;

R = bore_radius + mount_wall_thickness;

shelf_radius = bore_radius - shelf_width;

groove_radius = bore_radius + groove_offset;

groove_inner = groove_radius - groove_width/2;
groove_outer = groove_radius + groove_width/2;


// Lower clamp

clamp_y = -R - clamp_extension;

clamp_half_width = clamp_width / 2;
clamp_end_half_width = clamp_end_width / 2;

bolt_y = clamp_y + bolt_bottom_offset;
bolt_z = H / 2;

// Clamp attachment follows the curvature of the mount.
clamp_join_y = -sqrt(R*R - clamp_half_width*clamp_half_width)
               + clamp_body_overlap;

// Half-width of the tapered clamp at the bolt centerline.
function clamp_half_width_at(y) =
    y <= clamp_corner_height
    ? clamp_end_half_width + clamp_corner_width*y/clamp_corner_height
    : y < clamp_shoulder_height
      ? clamp_end_half_width + clamp_corner_width
        + (clamp_half_width-clamp_end_half_width-clamp_corner_width)
          *(y-clamp_corner_height)/(clamp_shoulder_height-clamp_corner_height)
      : clamp_half_width;

bolt_face_x = clamp_half_width_at(bolt_bottom_offset);
bolt_head_start = bolt_face_x - bolt_head_recess_depth;
nut_start = -bolt_face_x + nut_recess_depth;

// Cover

cover_ring_width = groove_width - 2*ring_side_clearance;
cover_ring_height = groove_depth - ring_axial_clearance;

cover_radius = R;
cover_bowl_radius = bore_radius;

cover_body_height =
    cover_floor_thickness + cover_bowl_depth;

cover_ring_inner =
    groove_radius - cover_ring_width/2;

cover_ring_outer =
    groove_radius + cover_ring_width/2;


// Fixed standard servo geometry.
servo_wall = 4;
servo_body_length = 41;
servo_opening_vertical_clearance = 1.0;
servo_body_width = 21;
servo_hole_pitch = 49;
servo_hole_cross_pitch = 10;
servo_screw_pilot = 1.5;
servo_shaft_offset = 10;
bearing_pocket_d = bearing_diameter - bearing_interference;
bearing_seat_opening_d = bearing_inner_diameter + 2*bearing_race_clearance;
bearing_boss_d = bearing_diameter + 2*bearing_boss_wall;
bearing_support_depth = max(servo_wall, bearing_thickness + bearing_seat_thickness);
servo_axis_y = cover_radius + servo_axis_above_cover;
servo_axis_z = H + cover_body_height + servo_axis_forward;
// Body extends toward the rear of the telescope from the shaft.
servo_center_z = servo_axis_z - servo_shaft_offset;
servo_box_external_x = max(servo_box_min_span + bearing_support_depth,
                           2*cover_radius*servo_box_width_ratio);
servo_box_x = servo_box_external_x/2;
// Offset box so the complete arm assembly is symmetric about X=0.
servo_box_center_x = (passive_arm_gap - servo_horn_offset)/2;
servo_driven_wall_x = servo_box_center_x + servo_box_x;
servo_passive_wall_x = servo_box_center_x - servo_box_x;
driven_arm_outer_x = servo_driven_wall_x + servo_horn_offset + cover_arm_x_width;
// Arm mounting coordinates in the closed assembly.
driven_arm_mount_x = driven_arm_outer_x - cover_arm_x_width/2;
passive_arm_mount_x = servo_passive_wall_x - passive_arm_gap - cover_arm_x_width/2;
arm_mount_x_positions = [driven_arm_mount_x, passive_arm_mount_x];
arm_screw_clearance_diameter = arm_screw_size + 0.3;
// Socket-head cap screw counterbores, including clearance.
arm_counterbore_diameter = arm_screw_size == 2 ? 4.1 : 5.8;
arm_counterbore_depth = arm_screw_size == 2 ? 2.2 : 3.2;
insert_min_floor = 1;
servo_box_y = servo_axis_y - servo_body_width/2 - servo_wall;
servo_box_z = 0;
servo_box_height = servo_center_z + servo_hole_pitch/2 + 5;
servo_box_width = servo_body_width + 2*servo_wall;

// ========================================
// PARAMETER VALIDATION
// ========================================

assert(arm_screw_size == 2 || arm_screw_size == 3,
    "Arm screw size must be M2 or M3.");
assert(insert_hole_diameter > 0 && insert_hole_depth > 0,
    "Invalid heat-set insert pocket dimensions.");
if (insert_hole_diameter <= arm_screw_size)
    echo("Check heat-set insert pocket diameter against the selected screw and insert specifications.");
assert(cover_floor_thickness >= insert_hole_depth + insert_min_floor,
    "Cover floor must be at least 1 mm thicker than insert hole depth.");
assert(arm_y_offset > insert_hole_diameter/2 && passive_arm_gap >= 0,
    "Invalid arm mounting offset or passive arm gap.");
assert(cover_arm_x_width >= max(insert_hole_diameter, arm_counterbore_diameter),
    "Arm width is insufficient for mounting hardware.");
for (x = arm_mount_x_positions) {
    assert(sqrt(x*x + arm_y_offset*arm_y_offset) + insert_hole_diameter/2 < cover_radius,
        "Heat-set insert pocket intersects cover edge.");
    // Check the arm footprint at the screw centerlines; end geometry is not yet defined.
    assert(sqrt(pow(abs(x)+cover_arm_x_width/2,2)+pow(arm_y_offset,2)) <= cover_radius,
        "Cover too small for arm width at mounting hole Y offset.");
}

assert(servo_horn_offset >= 0 && cover_arm_x_width > 0,
    "Invalid servo horn offset or cover arm width.");
assert(driven_arm_outer_x <= cover_radius,
    str("Cover too small: driven arm outer X = ", driven_arm_outer_x,
        " mm; cover radius = ", cover_radius, " mm."));

assert(bearing_diameter > 0 && bearing_thickness > 0 && bearing_inner_diameter > 0
       && bearing_interference >= 0 && bearing_pocket_d > bearing_seat_opening_d
       && bearing_chamfer >= 0 && bearing_chamfer < bearing_thickness
       && bearing_boss_wall > bearing_chamfer && bearing_seat_thickness > 0
       && bearing_race_clearance > 0,
    "Invalid bearing pocket or seat dimensions.");
assert(bearing_boss_d <= servo_box_width &&
       servo_axis_z-bearing_boss_d/2 >= servo_box_z &&
       servo_axis_z+bearing_boss_d/2 <= servo_box_z+servo_box_height,
    "Bearing boss exceeds passive wall dimensions.");
assert(servo_box_external_x-bearing_support_depth >= servo_box_min_span-0.000001,
    "Insufficient servo clearance behind bearing boss.");
assert(servo_box_min_span >= 30 && servo_box_width_ratio > 0 && servo_box_width_ratio <= 1,
    "Invalid servo box scaling dimensions.");

assert(clamp_bolt_size == 3 || clamp_bolt_size == 4 ||
       clamp_bolt_size == 5 || clamp_bolt_size == 6,
    "Clamp bolt size must be M3, M4, M5 or M6.");

assert(ota_diameter > 0,
    "OTA diameter must be positive.");

assert(ota_wall_thickness > 0,
    "OTA wall thickness must be positive.");

assert(shelf_radius >= ota_diameter/2 - ota_wall_thickness,
    "Stop shelf extends into optical aperture.");

assert(shelf_radius > 0,
    "Stop shelf aperture must be positive.");

assert(groove_inner - groove_chamfer >
       shelf_radius + edge_chamfer,
    "Insufficient material between groove and aperture.");

assert(groove_outer + groove_chamfer < R,
    "Registration groove exceeds mount wall.");

assert(H > ota_insertion_depth + shelf_chamfer,
    "Insufficient mount height for stop shelf.");

assert(H - groove_depth >
       ota_insertion_depth + shelf_chamfer,
    "Registration groove intersects telescope bore.");

assert(mount_wall_thickness > 0 && mount_clearance >= 0,
    "Invalid mount dimensions.");
assert(edge_chamfer >= 0 && 2*edge_chamfer < mount_wall_thickness && 2*edge_chamfer < H,
    "Invalid edge chamfer.");
assert(chamfer_steps >= 1 && floor(chamfer_steps) == chamfer_steps,
    "Chamfer steps must be a positive integer.");
assert(shelf_width > 0 && shelf_chamfer >= 0 && shelf_chamfer <= shelf_width
       && ota_insertion_depth >= edge_chamfer
       && ota_insertion_depth+shelf_chamfer < H-edge_chamfer,
    "Invalid shelf geometry.");
assert(groove_width > 0 && groove_depth > 0 && groove_chamfer >= 0
       && groove_chamfer <= groove_depth,
    "Invalid groove geometry.");
assert(clamp_half_width < R && clamp_end_half_width > clamp_gap/2
       && clamp_gap > 0 && clamp_extension > 0,
    "Invalid clamp dimensions.");
assert(clamp_corner_width > 0 && clamp_corner_height > 0
       && clamp_end_half_width+clamp_corner_width < clamp_half_width
       && clamp_shoulder_height > clamp_corner_height
       && clamp_body_overlap > 0 && clamp_join_y > clamp_y+clamp_shoulder_height,
    "Invalid clamp outline.");
assert(slot_entrance_chamfer >= 0 && clamp_gap/2+edge_chamfer < shelf_radius,
    "Invalid clamp slot.");
assert(bolt_diameter > 0 && bolt_head_diameter >= bolt_diameter && nut_width >= bolt_diameter
       && max(bolt_head_diameter,nut_width/cos(30)) < H,
    "Invalid clamp hardware dimensions.");
assert(bolt_bottom_offset > max(bolt_head_diameter,nut_width/cos(30))/2
       && bolt_bottom_offset < clamp_shoulder_height,
    "Invalid bolt centerline.");
assert(bolt_head_recess_depth > 0 && nut_recess_depth > 0
       && bolt_head_start > clamp_gap/2 && nut_start < -clamp_gap/2,
    "Hardware recess intersects clamp slot.");
assert(cover_floor_thickness > 0 && cover_bowl_depth > 0
       && cover_ring_width > 0 && cover_ring_height > 0
       && cover_ring_rounding >= 0 && ring_axial_clearance >= 0,
    "Invalid cover geometry.");

assert(cover_ring_width < groove_width,
    "Cover ring must be narrower than groove.");

assert(cover_ring_height <= groove_depth,
    "Cover ring exceeds groove depth.");

assert(cover_ring_rounding <= cover_ring_width/2,
    "Cover ring rounding exceeds half its width.");

assert(cover_ring_rounding <= cover_ring_height,
    "Cover ring rounding exceeds ring height.");

assert(cover_ring_inner >= cover_bowl_radius,
    "Cover ring intersects bowl cavity.");


// ========================================
// SHARED LOWER CLAMP OUTLINE
// ========================================

module clamp_outline() {
    polygon([
        [
            -clamp_half_width,
            clamp_join_y
        ],
        [
            -clamp_half_width,
            clamp_y + clamp_shoulder_height
        ],
        [
            -clamp_end_half_width - clamp_corner_width,
            clamp_y + clamp_corner_height
        ],
        [
            -clamp_end_half_width,
            clamp_y
        ],
        [
            clamp_end_half_width,
            clamp_y
        ],
        [
            clamp_end_half_width + clamp_corner_width,
            clamp_y + clamp_corner_height
        ],
        [
            clamp_half_width,
            clamp_y + clamp_shoulder_height
        ],
        [
            clamp_half_width,
            clamp_join_y
        ]
    ]);
}


// ========================================
// MOUNT BASE EXTERNAL OUTLINE
// ========================================

module outline() {
    union() {

        // Circular mount body
        circle(r = R);

        // Lower clamp extension
        clamp_outline();
    }
}


// ========================================
// MAIN MOUNT BODY
// ========================================

module blank() {

    step_height = edge_chamfer / chamfer_steps;

    union() {

        // Bottom edge chamfer
        if (edge_chamfer > 0) {
            for (i = [0 : chamfer_steps - 1]) {

                z = i * step_height;
                inset = edge_chamfer - z;

                translate([0, 0, z])
                    linear_extrude(
                        height = step_height + e
                    )
                        offset(delta = -inset)
                            outline();
            }
        }

        // Full-height body
        translate([0, 0, edge_chamfer])
            linear_extrude(
                height = H - edge_chamfer
            )
                outline();
    }
}


// ========================================
// TELESCOPE BORE AND STOP SHELF
// ========================================

module bore() {
    rotate_extrude()
        polygon([
            [0, -e],

            [
                bore_radius + edge_chamfer,
                -e
            ],
            [
                bore_radius + edge_chamfer,
                0
            ],
            [
                bore_radius,
                edge_chamfer
            ],
            [
                bore_radius,
                ota_insertion_depth
            ],
            [
                shelf_radius + shelf_chamfer,
                ota_insertion_depth
            ],
            [
                shelf_radius,
                ota_insertion_depth + shelf_chamfer
            ],
            [
                shelf_radius,
                H - edge_chamfer
            ],
            [
                shelf_radius + edge_chamfer,
                H
            ],
            [
                shelf_radius + edge_chamfer,
                H + e
            ],

            [0, H + e]
        ]);
}


// ========================================
// COVER REGISTRATION GROOVE
// ========================================

module groove() {
    rotate_extrude()
        polygon([
            [
                groove_inner,
                H - groove_depth
            ],
            [
                groove_outer,
                H - groove_depth
            ],
            [
                groove_outer,
                H - groove_chamfer
            ],
            [
                groove_outer + groove_chamfer,
                H
            ],
            [
                groove_outer + groove_chamfer,
                H + e
            ],
            [
                groove_inner - groove_chamfer,
                H + e
            ],
            [
                groove_inner - groove_chamfer,
                H
            ],
            [
                groove_inner,
                H - groove_chamfer
            ]
        ]);
}


// ========================================
// CLAMP ADJUSTMENT SLOT
// ========================================

module slot() {

    g = clamp_gap / 2;
    c = edge_chamfer;

    slot_start = clamp_y - e;
    slot_end = -sqrt(shelf_radius*shelf_radius - (g+c)*(g+c)) + e;

    // Main slot with top and bottom chamfers
    translate([0, slot_start, 0])
        rotate([-90, 0, 0])
            linear_extrude(
                height = slot_end - slot_start
            )
                polygon([
                    [-g-c, e],
                    [g+c, e],
                    [g+c, 0],
                    [g, -c],
                    [g, -H+c],
                    [g+c, -H],
                    [g+c, -H-e],
                    [-g-c, -H-e],
                    [-g-c, -H],
                    [-g, -H+c],
                    [-g, -c],
                    [-g-c, 0]
                ]);

    // Outer slot entrance chamfers
    translate([0, 0, -e])
        linear_extrude(height = H + 2*e)
            polygon([
                [-g-2*slot_entrance_chamfer, clamp_y-4*slot_entrance_chamfer],
                [g+2*slot_entrance_chamfer, clamp_y-4*slot_entrance_chamfer],
                [g+2*slot_entrance_chamfer, clamp_y-slot_entrance_chamfer],
                [g, clamp_y+slot_entrance_chamfer],
                [-g, clamp_y+slot_entrance_chamfer],
                [-g-2*slot_entrance_chamfer, clamp_y-slot_entrance_chamfer]
            ]);
}


// ========================================
// CLAMP HARDWARE RECESSES
// ========================================

module hardware() {

    cut_length = clamp_width + 2*e;

    // Through-bolt hole
    translate([
        -cut_length/2,
        bolt_y,
        bolt_z
    ])
        rotate([0, 90, 0])
            cylinder(
                d = bolt_diameter,
                h = cut_length
            );

    // Bolt head recess
    translate([
        bolt_head_start,
        bolt_y,
        bolt_z
    ])
        rotate([0, 90, 0])
            cylinder(
                d = bolt_head_diameter,
                h = cut_length
            );

    // Captive hex nut recess
    translate([
        nut_start,
        bolt_y,
        bolt_z
    ])
        rotate([0, -90, 0])
            cylinder(
                d = nut_width / cos(30),
                h = cut_length,
                $fn = 6
            );
}


// ========================================
// INTEGRATED SERVO BOX
// ========================================

module servo_box_outer() {
    translate([servo_passive_wall_x,servo_box_y,servo_box_z])
        cube([2*servo_box_x,servo_box_width,servo_box_height]);
}

module servo_box_bridge() {
    assert(servo_box_z >= 0 && servo_box_z < H, "Servo box rear must overlap mount height and stay above print bed.");
    // Blend the ring into the rear portion of the box. Bore and groove
    // are cut after the union, so the optical interface stays unchanged.
    hull() {
        translate([0,R-4,0])
            linear_extrude(height=H)
                hull() for(x=[servo_passive_wall_x+4,servo_driven_wall_x-4])
                    translate([x,-5]) circle(r=4);
        translate([servo_passive_wall_x,servo_box_y,servo_box_z])
            cube([2*servo_box_x,servo_wall,min(H-servo_box_z,servo_box_height)]);
    }
}

module servo_box_cuts() {
    // Internal cavity, open through the top for support-free access.
    difference() {
        translate([servo_passive_wall_x+servo_wall,servo_box_y+servo_wall,servo_box_z+servo_wall])
            cube([2*servo_box_x-2*servo_wall,servo_box_width-2*servo_wall,servo_box_height-servo_wall+e]);
        // Preserve a coaxial internal boss from the cavity cut.
        translate([servo_passive_wall_x+servo_wall-e,servo_axis_y,servo_axis_z])
            rotate([0,90,0]) cylinder(d=bearing_boss_d,h=bearing_support_depth-servo_wall+e);
    }
    translate([servo_driven_wall_x-servo_wall-e,
               servo_axis_y-servo_body_width/2,
               servo_center_z-servo_body_length/2-servo_opening_vertical_clearance])
        cube([servo_wall+2*e,
              servo_body_width,
              servo_body_length+2*servo_opening_vertical_clearance]);
    // Four pilot holes for servo mounting screws.
    for(y=[-servo_hole_cross_pitch/2,servo_hole_cross_pitch/2],z=[-servo_hole_pitch/2,servo_hole_pitch/2])
        translate([servo_driven_wall_x+e,servo_axis_y+y,servo_center_z+z])
            rotate([0,-90,0]) cylinder(d=servo_screw_pilot,h=servo_wall+2*e);
    // Bearing pocket: outside face to bearing seat, exactly bearing thickness.
    translate([servo_passive_wall_x-e,servo_axis_y,servo_axis_z])
        rotate([0,90,0]) cylinder(d=bearing_pocket_d,h=bearing_thickness+e);
    // Entry chamfer on the outside face.
    if (bearing_chamfer > 0)
        translate([servo_passive_wall_x-e,servo_axis_y,servo_axis_z])
            rotate([0,90,0]) cylinder(d1=bearing_pocket_d+2*(bearing_chamfer+e),
                d2=bearing_pocket_d,h=bearing_chamfer+e);
    // Smaller through opening leaves an annular seat for the outer race.
    translate([servo_passive_wall_x-e,servo_axis_y,servo_axis_z])
        rotate([0,90,0]) cylinder(d=bearing_seat_opening_d,h=bearing_support_depth+2*e);
    // Cable exit through the rear end.
    translate([servo_box_center_x-6,servo_axis_y-3,servo_box_z-e]) cube([12,5,servo_wall+2*e]);
}

module mount_base() {
    difference() {
        union() {
            blank();
            servo_box_bridge();
            servo_box_outer();
        }
        bore();
        groove();
        slot();
        hardware();
        servo_box_cuts();
    }
}


// ========================================
// COVER EXTERNAL OUTLINE
// ========================================

module cover_outline() {
    union() {

        // Completely circular cover
        circle(r = cover_radius);

        // Retain lower bump without clamp gap
        clamp_outline();
    }
}


// ========================================
// BOWLED COVER BODY
// ========================================

module cover_body() {
    difference() {

        // External body
        linear_extrude(height = cover_body_height)
            cover_outline();

        // Blind insert pockets from exterior face (local Z=0).
        // Closed cover rotates 180 degrees about Y, reversing local X.
        for (x = arm_mount_x_positions, y = [-arm_y_offset, arm_y_offset])
            translate([-x, y, -e])
                cylinder(d=insert_hole_diameter, h=insert_hole_depth+e);

        // EL termination slot: immediately inboard of the driven arm.
        // Local X reverses when the cover is installed.
        el_slot_width = 16;
        el_slot_height = 5.5;
        el_arm_clearance = 1;
        el_slot_x = max(0, driven_arm_mount_x - cover_arm_x_width/2
                           - el_slot_width/2 - el_arm_clearance);
        el_slot_angle = asin(el_slot_x/cover_radius);
        rotate([0, 0, el_slot_angle])
            translate([-el_slot_width/2, 0, cover_floor_thickness])
                cube([el_slot_width, cover_radius+e, el_slot_height]);

        // Internal bowl cavity
        translate([0, 0, cover_floor_thickness])
            cylinder(
                r = cover_bowl_radius,
                h = cover_bowl_depth + e
            );
    }
}


// ========================================
// ROUNDED COVER REGISTRATION RING
// ========================================

module cover_registration_ring() {

    ri = cover_ring_inner;
    ro = cover_ring_outer;

    cr = cover_ring_rounding;

    z0 = cover_body_height - e;
    z1 = cover_body_height
         + cover_ring_height - cr;

    arc_steps = 24;

    rotate_extrude()
        polygon(
            concat(

                // Base and outer vertical wall
                [
                    [ri, z0],
                    [ro, z0],
                    [ro, z1]
                ],

                // Rounded outer insertion edge
                [
                    for (i = [1 : arc_steps])
                        let(a = 90*i/arc_steps)
                        [
                            ro-cr + cr*cos(a),
                            z1 + cr*sin(a)
                        ]
                ],

                // Rounded inner insertion edge
                [
                    for (i = [0 : arc_steps])
                        let(a = 90 + 90*i/arc_steps)
                        [
                            ri+cr + cr*cos(a),
                            z1 + cr*sin(a)
                        ]
                ]
            )
        );
}


// ========================================
// COMPLETE COVER
// ========================================

module cover() {
    union() {
        cover_body();
        cover_registration_ring();
    }
}


// ========================================
// COVER IN CLOSED POSITION
// ========================================

module closed_cover() {
    translate([0, servo_axis_y, servo_axis_z])
        rotate([-Lid_Angle, 0, 0])
            translate([0, -servo_axis_y, -servo_axis_z])
                translate([0, 0, H + cover_body_height])
                    rotate([0, 180, 0])
                        cover();
}


// ========================================
// REFERENCE STANDARD RC SERVO
// ========================================

module standard_servo(clearance = 0.0, include_horns = false, horn_angle = 0, horn_offset = 19.5) {
    body_l = 40.5 + clearance * 2;
    body_w = 20.0 + clearance * 2;
    body_h = 38.0 + clearance;
    flange_l = 54.0 + clearance * 2;
    flange_w = 20.0 + clearance * 2;
    flange_t = 2.5;
    flange_z_from_top = 10.0;
    hole_dx = 49.5;
    hole_dy = 10.0;
    hole_r = 2.15;
    shaft_offset_x = 10.0;
    boss_r = 6.0 + clearance;
    boss_h = 4.0;
    spline_r = 2.95 + clearance;
    spline_h = 4.0;

    translate([-shaft_offset_x, 0, -flange_z_from_top]) {
        color("DimGray") {
            translate([-body_l/2, -body_w/2, -body_h + flange_z_from_top])
                cube([body_l, body_w, body_h]);
            difference() {
                translate([-flange_l/2, -flange_w/2, -flange_t])
                    cube([flange_l, flange_w, flange_t]);
                if (clearance == 0)
                    for (x = [-hole_dx/2, hole_dx/2], y = [-hole_dy/2, hole_dy/2])
                        translate([x, y, -flange_t - 0.5])
                            cylinder(h = flange_t + 1, r = hole_r, $fn = 24);
            }
            translate([shaft_offset_x, 0, flange_z_from_top])
                cylinder(h = boss_h, r = boss_r, $fn = 36);
            translate([-body_l/2 - 4, -3.5 - clearance, -body_h + flange_z_from_top + 4])
                cube([5, 7 + clearance * 2, 6 + clearance]);
        }
        color("Silver")
            translate([shaft_offset_x, 0, flange_z_from_top + boss_h])
                cylinder(h = spline_h, r = spline_r, $fn = 25);
        if (include_horns)
            color("Black")
                translate([shaft_offset_x, 0,
                           horn_offset - flange_t - 2 + 0.19])
                    cylinder(h = 2, d = 20.75, $fn = 120);
    }
}

module installed_servo() {
    // Supplied model flange underside is at local Z = -12.5.
    // Local X maps to assembly +Z; local Y to -Y; local Z to +X.
    // Horn points toward the cover center (-Y), parallel to its face.
    multmatrix([[0,0,1,servo_driven_wall_x+12.5],
                [0,-1,0,servo_axis_y],
                [1,0,0,servo_axis_z],
                [0,0,0,1]])
        standard_servo(clearance=0, include_horns=true, horn_angle=90,
                       horn_offset=servo_horn_offset);
}

// Flat-bottom capsule cut, shared by both future arm designs.
module arm_mount_slot(d, h) {
    hull() for (dy = [-arm_y_travel/2, arm_y_travel/2])
        translate([0,dy,0]) cylinder(d=d,h=h);
}

module right_arm() {
    w = cover_arm_x_width;
    x = passive_arm_mount_x;
    lid_z = H + cover_body_height;
    foot_t = max(6, ( (arm_screw_size == 2 ? 4 : 6) - arm_screw_clearance_diameter)/2 + 3); // Preserve V29 arm thickness.
    hub_r = max(w/2+2, bearing_inner_diameter/2+3, servo_axis_forward+2);
    nose_y = -arm_y_offset - arm_y_travel/2;
    lip_depth = min(2, cover_body_height);
    lip_clearance = 0.2;
    shaft_d = bearing_inner_diameter - 0.10;
    shaft_length = passive_arm_gap + bearing_thickness;
    c = 0.4;
    assert(arm_y_travel >= 0 && arm_y_travel + arm_counterbore_diameter < 2*arm_y_offset,
           "Arm mounting slots overlap or travel is invalid.");
    assert(shaft_d > 0, "Invalid passive shaft diameter.");
    assert(sqrt(x*x+nose_y*nose_y)+w/2 <= cover_radius,
           "Cover too small for passive arm mounting foot.");
    render(convexity=10) difference() {
        union() {
            // Constant-width strap and hub share exact planar side faces.
            // No chamfer or rounded strap termination at the hub junction.
            translate([x-w/2, nose_y, lid_z-lip_depth])
                cube([w, servo_axis_y-nose_y, foot_t+lip_depth]);
            translate([x,nose_y,lid_z-lip_depth])
                cylinder(r=w/2,h=foot_t+lip_depth);
            intersection() {
                translate([x-w/2,servo_axis_y,servo_axis_z])
                    rotate([0,90,0]) cylinder(r=hub_r,h=w);
                translate([x-w/2-e,servo_axis_y-hub_r-e,lid_z-lip_depth])
                    cube([w+2*e,2*hub_r+2*e,hub_r+servo_axis_z-lid_z+lip_depth+e]);
            }
            // Integral shaft, extending inward from the hub face.
            translate([x+w/2-e,servo_axis_y,servo_axis_z])
                rotate([0,90,0]) cylinder(d=shaft_d,h=shaft_length+e-0.3);
            translate([servo_passive_wall_x+bearing_thickness-0.3-e,servo_axis_y,servo_axis_z])
                rotate([0,90,0]) cylinder(d1=shaft_d,d2=max(0.1,shaft_d-0.6),h=0.3+e);
        }
        // Sweep lid clearance along Y so the registration step permits full travel.
        translate([0,0,lid_z-lip_depth-e])
            hull() for (dy = [-arm_y_travel/2, arm_y_travel/2])
                translate([0,dy,0])
                    cylinder(r=cover_radius+lip_clearance,h=lip_depth+e);
        for(y=[-arm_y_offset,arm_y_offset]) {
            translate([x,y,lid_z-e])
                arm_mount_slot(d=arm_screw_clearance_diameter,h=foot_t+2*e);
            translate([x,y,lid_z+foot_t-arm_counterbore_depth])
                arm_mount_slot(d=arm_counterbore_diameter,h=arm_counterbore_depth+e);
        }
    }
}

// Shared driven hub geometry for arm and removable access plug.
function driven_hub_radius() = max(cover_arm_x_width/2+2, 20.75/2, servo_axis_forward+2);
driven_access_diameter = 8;

module left_arm() {
    w = cover_arm_x_width;
    x = driven_arm_mount_x;
    lid_z = H + cover_body_height;
    foot_t = max(6, ( (arm_screw_size == 2 ? 4 : 6) - arm_screw_clearance_diameter)/2 + 3); // Preserve V29 arm thickness.
    hub_r = driven_hub_radius();
    nose_y = -arm_y_offset - arm_y_travel/2;
    lip_depth = min(2, cover_body_height);
    lip_clearance = 0.2;
    c = 0.4;
    assert(arm_y_travel >= 0 && arm_y_travel + arm_counterbore_diameter < 2*arm_y_offset,
           "Arm mounting slots overlap or travel is invalid.");
    assert(sqrt(x*x+nose_y*nose_y)+w/2 <= cover_radius,
           "Cover too small for driven arm mounting foot.");
    render(convexity=10) difference() {
        union() {
            // Constant-width strap and hub share exact planar side faces.
            // No chamfer or rounded strap termination at the hub junction.
            translate([x-w/2, nose_y, lid_z-lip_depth])
                cube([w, servo_axis_y-nose_y, foot_t+lip_depth]);
            translate([x,nose_y,lid_z-lip_depth])
                cylinder(r=w/2,h=foot_t+lip_depth);
            translate([x-w/2,servo_axis_y,servo_axis_z])
                rotate([0,90,0]) cylinder(r=hub_r,h=w);
        }
        // Circular horn seats 0.19 mm deeper, preserving external X datums.
        translate([x-w/2-e,servo_axis_y,servo_axis_z])
            rotate([0,90,0]) cylinder(d=21.25,h=0.19+e);
        // Central retaining screw and screwdriver access.
        translate([x-w/2-e,servo_axis_y,servo_axis_z])
            rotate([0,90,0]) cylinder(d=driven_access_diameter,h=w+2*e);
        // Four opposing center holes, nominal 14.3 mm pitch.
        // M2 clearance; drill plastic horn to suit chosen hardware.
        for (angle=[0,90,180,270]) {
            yy=servo_axis_y+7.15*cos(angle);
            zz=servo_axis_z+7.15*sin(angle);
            translate([x-w/2-e,yy,zz])
                rotate([0,90,0]) cylinder(d=2.3,h=w+2*e);
            translate([x+w/2-2.2,yy,zz])
                rotate([0,90,0]) cylinder(d=4.1,h=2.2+e);
        }
        // Sweep lid clearance along Y so the registration step permits full travel.
        translate([0,0,lid_z-lip_depth-e])
            hull() for (dy = [-arm_y_travel/2, arm_y_travel/2])
                translate([0,dy,0])
                    cylinder(r=cover_radius+lip_clearance,h=lip_depth+e);
        for(y=[-arm_y_offset,arm_y_offset]) {
            translate([x,y,lid_z-e])
                arm_mount_slot(d=arm_screw_clearance_diameter,h=foot_t+2*e);
            translate([x,y,lid_z+foot_t-arm_counterbore_depth])
                arm_mount_slot(d=arm_counterbore_diameter,h=arm_counterbore_depth+e);
        }
    }
}

// Removable driven-arm access plug and EL wire clip.
// Local Z=0 is the flat exterior face: print this face on the bed.
module el_wire_clip() {
    flange_r = driven_hub_radius()+1;
    flange_t = 2;
    stem_d = driven_access_diameter-0.25;
    stem_length = min(5, cover_arm_x_width-2);
    stem_wall = 1.25;
    snap_d = driven_access_diameter+0.30;
    split_width = 1.2;
    wire_d = 3.2; // Nominal bundled EL wire diameter; adjust to actual cable.
    clip_wall = 1.5;
    clip_r = wire_d/2+clip_wall;
    clip_center = flange_r+clip_r-0.6;
    clip_mouth = 2.2;
    assert(stem_length > 2, "Driven arm too thin for access plug.");
    union() {
        // Flat cap and side-entry C clip, sharing the same print plane.
        difference() {
            union() {
                cylinder(r=flange_r,h=flange_t);
                hull() {
                    translate([flange_r-1,0,0]) cylinder(r=1.5,h=flange_t);
                    translate([clip_center,0,0]) cylinder(r=clip_r,h=flange_t);
                }
            }
            translate([clip_center,0,-e]) cylinder(d=wire_d,h=flange_t+2*e);
            translate([clip_center,-clip_mouth/2,-e])
                cube([clip_r+e,clip_mouth,flange_t+2*e]);
        }
        // Split hollow stem with tapered interference ribs. The existing
        // straight access bore provides friction retention, not a latch recess.
        difference() {
            union() {
                translate([0,0,flange_t-e]) cylinder(d=stem_d,h=stem_length+e);
                translate([0,0,flange_t+stem_length-2])
                    cylinder(d1=stem_d,d2=snap_d,h=0.8);
                translate([0,0,flange_t+stem_length-1.2])
                    cylinder(d1=snap_d,d2=stem_d-0.6,h=1.2);
            }
            translate([0,0,flange_t])
                cylinder(d=stem_d-2*stem_wall,h=stem_length+e);
            translate([-split_width/2,-snap_d/2-e,flange_t])
                cube([split_width,snap_d+2*e,stem_length+e]);
        }
    }
}

module installed_el_wire_clip() {
    // Local +Z points inward; clip extends toward the lid (-Y).
    translate([driven_arm_outer_x+2,servo_axis_y,servo_axis_z])
        multmatrix([[0,0,-1,0],[-1,0,0,0],[0,1,0,0],[0,0,0,1]])
            el_wire_clip();
}

// Removable friction-snap top; no modifications to the existing box.
module servo_box_top() {
    top_z = servo_box_z + servo_box_height;
    top_t = 2;
    tab_depth = 4;
    tab_t = 1.2;
    tab_root_t = 2.4;
    tab_root_taper_depth = 2.5;
    tab_w = 5;
    grip = 0.15;
    inner_y = servo_box_width/2-servo_wall;
    // Print with exterior face on the bed. Four flexible tapered tabs
    // grip the smooth interior side walls; no mating latch holes needed.
    difference() {
        union() {
            translate([servo_passive_wall_x,servo_box_y,top_z])
                cube([servo_box_external_x,servo_box_width,top_t]);
            for (side=[-1,1], dx=[-1,1])
                translate([servo_box_center_x+dx*(servo_box_external_x-2*servo_wall)/4-tab_w/2,
                           servo_axis_y,top_z])
                    multmatrix([[0,0,1,0],[side,0,0,0],[0,1,0,0],[0,0,0,1]])
                        linear_extrude(height=tab_w)
                            polygon([[inner_y-tab_root_t, e], [inner_y-0.1,e],
                                     [inner_y+grip,-1.2], [inner_y-0.35,-tab_depth],
                                     [inner_y-tab_t,-tab_depth],
                                     [inner_y-tab_t,-tab_root_taper_depth]]);
        }
        // Small underside pry relief on the rear edge, away from tabs.
        translate([servo_box_center_x-4,servo_box_y+servo_box_width-1.5,top_z-e])
            cube([8,1.5+e,0.8]);
    }
}

// ========================================
// ASSEMBLY
// ========================================

if (Show_Mount_Base)
    color("DarkSlateGray")
        mount_base();

if (Show_Servo_Box_Top)
    color("DarkSlateGray")
        servo_box_top();

if (Show_Cover)
    color("LightGray")
        closed_cover();

if (Show_Servo)
    installed_servo();

module rotate_with_lid() {
    translate([0, servo_axis_y, servo_axis_z])
        rotate([-Lid_Angle, 0, 0])
            translate([0, -servo_axis_y, -servo_axis_z])
                children();
}

if (Show_Right_Arm)
    color("SlateGray")
        rotate_with_lid()
            right_arm();

if (Show_Left_Arm)
    color("SlateGray")
        rotate_with_lid()
            left_arm();

if (Show_EL_Wire_Clip)
    color("DimGray")
        rotate_with_lid()
            installed_el_wire_clip();

*color("Red")
    render()
        intersection() {
            mount_base();
            closed_cover();
        }  
