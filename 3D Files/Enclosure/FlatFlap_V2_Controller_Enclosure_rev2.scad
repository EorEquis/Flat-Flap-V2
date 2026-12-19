// FlatFlap V2 Controller Enclosure
// All dimensions in mm

/* [Display] */

show_enclosure = true;
show_lid = true;
exploded_view = false;
exploded_distance = 20.00;

/* [Internal Dimensions] */

inside_length = 120.00;
inside_width = 90.00;
inside_height = 40.00;

/* [Enclosure] */

wall_thickness = 2.50;
floor_thickness = 2.50;
corner_radius = 4.00;

/* [PCB Mounting Bosses] */

bosses_enabled = true;
boss_x_from_wall = 75.00;
boss_y_spacing = 46.15;
boss_height = 15.00;
boss_diameter = 6.00;
boss_pilot_diameter = 1.60;
boss_pilot_depth = 8.00;

/* [PCB Support Bosses] */

supports_enabled = true;
support_x_from_wall = 15.00;
support_height = 10.00;

/* [Side Wall Holes] */

wall_holes_enabled = true;
wall_hole_diameter = 8.50;

positive_y_hole_1 = 30.00;
positive_y_hole_2 = 60.00;
negative_y_hole_1 = 30.00;
negative_y_hole_1_diameter = 22.00;
negative_y_hole_2_diameter = 17.50;
negative_y_hole_spacing = 25.00;

/* [Lid] */

lid_thickness = 2.50;
lip_depth = 6.00;
lip_thickness = 1.60;
lip_clearance = 0.25;

/* [Lid Ventilation] */

ventilation_enabled = true;
vent_slot_count = 8; // [1:1:20]
vent_slot_length = 80.00;
vent_slot_width = 4.00; // 0.1
vent_slot_spacing = 5.00;

/* [Snap Fit] */

snap_width = 12.00;
snap_height = 2.00;
snap_projection = 0.65;
snap_clearance = 0.20;

/* [Hidden] */

$fn = 80;
epsilon = 0.01;

outside_length = inside_length + 2 * wall_thickness;
outside_width = inside_width + 2 * wall_thickness;
outside_height = inside_height + floor_thickness;

inside_radius = max(
    corner_radius - wall_thickness, 0
);

lip_length = inside_length - 2 * lip_clearance;
lip_width = inside_width - 2 * lip_clearance;
lip_radius = max(inside_radius - lip_clearance, 0);

snap_z = lip_depth - snap_height;

snap_positions = [
    -inside_length / 4,
     inside_length / 4
];

boss_x = -inside_length / 2 + boss_x_from_wall;
support_x = -inside_length / 2 + support_x_from_wall;

wall_hole_z = outside_height / 2;
negative_y_hole_2 = negative_y_hole_1 + negative_y_hole_spacing;

vent_total_width =
    vent_slot_count * vent_slot_width
    + (vent_slot_count - 1) * vent_slot_spacing;


// Validation

assert(wall_thickness > snap_projection + snap_clearance);
assert(lip_depth > snap_height);
assert(lip_length > 2 * lip_thickness);
assert(lip_width > 2 * lip_thickness);
assert(snap_projection > lip_clearance);

if (bosses_enabled || supports_enabled) {

    assert(boss_diameter > 0,
        "Boss diameter must be positive.");

    assert(boss_y_spacing > boss_diameter,
        "Bosses overlap along Y.");

    assert(
        boss_y_spacing / 2 + boss_diameter / 2
            <= inside_width / 2,
        "Bosses intersect Y wall."
    );
}

if (bosses_enabled) {

    assert(boss_height > 0,
        "Boss height must be positive.");

    assert(boss_height <= inside_height,
        "Bosses exceed enclosure height.");

    assert(boss_diameter > boss_pilot_diameter,
        "Boss diameter must exceed pilot diameter.");

    assert(boss_pilot_diameter > 0,
        "Pilot diameter must be positive.");

    assert(
        boss_pilot_depth > 0 &&
        boss_pilot_depth < boss_height,
        "Pilot holes must remain blind."
    );

    assert(
        abs(boss_x) + boss_diameter / 2
            <= inside_length / 2,
        "Mounting bosses intersect X wall."
    );
}

if (supports_enabled) {

    assert(support_height > 0,
        "Support height must be positive.");

    assert(support_height <= inside_height,
        "Supports exceed enclosure height.");

    assert(
        abs(support_x) + boss_diameter / 2
            <= inside_length / 2,
        "Support bosses intersect X wall."
    );
}

if (bosses_enabled && supports_enabled) {

    assert(
        abs(boss_x - support_x) > boss_diameter,
        "Mounting and support bosses overlap."
    );
}

if (wall_holes_enabled) {

    assert(wall_hole_diameter > 0,
        "Wall hole diameter must be positive.");

    assert(negative_y_hole_2_diameter > 0,
        "Negative Y hole 2 diameter must be positive.");

    assert(negative_y_hole_1_diameter > 0,
        "Large wall hole diameter must be positive.");

    for (hole = [
        [positive_y_hole_1, wall_hole_diameter],
        [positive_y_hole_2, wall_hole_diameter],
        [negative_y_hole_1, negative_y_hole_1_diameter],
        [negative_y_hole_2, negative_y_hole_2_diameter]
    ]) {
        position = hole[0];
        radius = hole[1] / 2;

        assert(
            position - radius > inside_radius &&
            position + radius < inside_length - inside_radius,
            "Wall hole intersects enclosure corner."
        );
        assert(wall_hole_z - radius > floor_thickness,
            "Wall hole intersects enclosure floor.");
        assert(wall_hole_z + radius < outside_height - lip_depth,
            "Wall hole intersects lid registration area.");
    }

    assert(
        abs(positive_y_hole_1 - positive_y_hole_2)
            > wall_hole_diameter,
        "Positive Y wall holes overlap."
    );
    assert(
        negative_y_hole_spacing >
            (negative_y_hole_1_diameter + negative_y_hole_2_diameter) / 2,
        "Negative Y wall holes overlap."
    );
}

if (ventilation_enabled) {

    assert(vent_slot_count >= 1,
        "At least one ventilation slot is required.");

    assert(vent_slot_count == floor(vent_slot_count),
        "Ventilation slot count must be an integer.");

    assert(vent_slot_width > 0,
        "Ventilation slot width must be positive.");

    assert(vent_slot_length >= vent_slot_width,
        "Ventilation slot length must be >= width.");

    assert(vent_slot_spacing > 0,
        "Ventilation slot spacing must be positive.");

    assert(
        vent_slot_length <
        lip_length - 2 * lip_thickness,
        "Ventilation slots extend into lid lip."
    );

    assert(
        vent_total_width <
        lip_width - 2 * lip_thickness,
        "Ventilation slots extend into lid lip."
    );
}


// Rounded rectangular solid, centered in X and Y

module rounded_box(length, width, height, radius) {

    r = min(radius, length / 2, width / 2);

    linear_extrude(height = height)
        if (r > 0)
            hull()
                for (x = [-1, 1])
                    for (y = [-1, 1])
                        translate([
                            x * (length / 2 - r),
                            y * (width / 2 - r)
                        ])
                            circle(r = r);
        else
            square([length, width], center = true);
}


// Enclosure snap recesses

module snap_recesses() {

    recess_depth =
        snap_projection - lip_clearance
        + snap_clearance;

    for (x = snap_positions)
        for (side = [-1, 1])

            translate([
                x,
                side * (
                    inside_width / 2
                    + recess_depth / 2
                    - epsilon / 2
                ),
                outside_height
                    - snap_z
                    - snap_height / 2
            ])
                cube([
                    snap_width + 2 * snap_clearance,
                    recess_depth + epsilon,
                    snap_height + 2 * snap_clearance
                ], center = true);
}


// Individual side wall through-hole

module wall_hole(side, x_from_wall, diameter = wall_hole_diameter) {

    translate([
        -inside_length / 2 + x_from_wall,
        side * (
            inside_width / 2 + wall_thickness / 2
        ),
        wall_hole_z
    ])
        rotate([90, 0, 0])
            cylinder(
                h = wall_thickness + 2 * epsilon,
                d = diameter,
                center = true
            );
}


// Side wall hole arrangement

module wall_holes() {

    wall_hole(1, positive_y_hole_1);
    wall_hole(1, positive_y_hole_2);
    wall_hole(-1, negative_y_hole_1, negative_y_hole_1_diameter);
    wall_hole(-1, negative_y_hole_2, negative_y_hole_2_diameter);
}


// Individual PCB mounting boss
// Z = 0 is the internal floor surface

module mounting_boss() {

    difference() {

        translate([0, 0, -epsilon])
            cylinder(
                h = boss_height + epsilon,
                d = boss_diameter
            );

        translate([
            0,
            0,
            boss_height - boss_pilot_depth
        ])
            cylinder(
                h = boss_pilot_depth + epsilon,
                d = boss_pilot_diameter
            );
    }
}


// PCB mounting boss pair

module mounting_bosses() {

    for (side = [-1, 1])

        translate([
            boss_x,
            side * boss_y_spacing / 2,
            floor_thickness
        ])
            mounting_boss();
}


// Individual solid PCB support boss

module support_boss() {

    translate([0, 0, -epsilon])
        cylinder(
            h = support_height + epsilon,
            d = boss_diameter
        );
}


// PCB support boss pair

module support_bosses() {

    for (side = [-1, 1])

        translate([
            support_x,
            side * boss_y_spacing / 2,
            floor_thickness
        ])
            support_boss();
}


// Main enclosure

module enclosure() {

    union() {

        difference() {

            rounded_box(
                outside_length,
                outside_width,
                outside_height,
                corner_radius
            );

            translate([0, 0, floor_thickness])
                rounded_box(
                    inside_length,
                    inside_width,
                    inside_height + epsilon,
                    inside_radius
                );

            snap_recesses();

            if (wall_holes_enabled)
                wall_holes();
        }

        if (bosses_enabled)
            mounting_bosses();

        if (supports_enabled)
            support_bosses();
    }
}


// Snap-fit retaining ridge
// Sloped insertion face and flat retaining shoulder

module snap_tab() {

    rotate([90, 0, 90])
        linear_extrude(
            height = snap_width,
            center = true
        )
            polygon([
                [-epsilon, 0],
                [snap_projection, 0],
                [-epsilon, -snap_height]
            ]);
}


// Lid registration lip

module lid_lip() {

    translate([0, 0, -lip_depth])

        difference() {

            rounded_box(
                lip_length,
                lip_width,
                lip_depth + epsilon,
                lip_radius
            );

            translate([0, 0, -epsilon])
                rounded_box(
                    lip_length - 2 * lip_thickness,
                    lip_width - 2 * lip_thickness,
                    lip_depth + 3 * epsilon,
                    max(lip_radius - lip_thickness, 0)
                );
        }
}


// Individual rounded ventilation slot

module ventilation_slot() {

    rounded_box(
        vent_slot_length,
        vent_slot_width,
        lid_thickness + 2 * epsilon,
        vent_slot_width / 2
    );
}


// Centered ventilation slot array

module ventilation_slots() {

    for (i = [0 : vent_slot_count - 1])

        translate([
            0,
            (i - (vent_slot_count - 1) / 2)
                * (vent_slot_width + vent_slot_spacing),
            -epsilon
        ])
            ventilation_slot();
}


// Lid assembly
// Z = 0 is the underside of the lid plate

module lid() {

    union() {

        difference() {

            rounded_box(
                outside_length,
                outside_width,
                lid_thickness,
                corner_radius
            );

            if (ventilation_enabled)
                ventilation_slots();
        }

        lid_lip();

        for (x = snap_positions)
            for (side = [-1, 1])

                translate([
                    x,
                    side * lip_width / 2,
                    -snap_z
                ])
                    rotate([
                        0,
                        0,
                        side == 1 ? 0 : 180
                    ])
                        snap_tab();
    }
}


// Display

if (show_enclosure)
    color("DimGray")
        enclosure();

if (show_lid)
    color("SteelBlue")
        translate([
            0,
            0,
            outside_height
                + (exploded_view ? exploded_distance : 0)
        ])
            lid();


// Dimensional information

echo("Internal length", inside_length);
echo("Internal width", inside_width);
echo("Internal height", inside_height);

echo("External length", outside_length);
echo("External width", outside_width);
echo("External assembled height",
    outside_height + lid_thickness);

if (bosses_enabled) {

    echo("Boss 1 center", [
        boss_x,
        -boss_y_spacing / 2
    ]);

    echo("Boss 2 center", [
        boss_x,
        boss_y_spacing / 2
    ]);

    echo("Boss mounting surface Z",
        floor_thickness + boss_height);

    echo("Boss center-to-center spacing",
        boss_y_spacing);

    echo("Boss pilot diameter",
        boss_pilot_diameter);

    echo("Boss pilot depth",
        boss_pilot_depth);
}

if (supports_enabled) {

    echo("Support 1 center", [
        support_x,
        -boss_y_spacing / 2
    ]);

    echo("Support 2 center", [
        support_x,
        boss_y_spacing / 2
    ]);

    echo("Support surface Z",
        floor_thickness + support_height);
}

if (bosses_enabled && supports_enabled) {

    echo("Mounting to support center distance",
        abs(boss_x - support_x));
}

if (wall_holes_enabled) {

    echo("Wall hole diameter", wall_hole_diameter);
    echo("Wall hole center Z", wall_hole_z);

    echo("Positive Y hole 1 center X",
        -inside_length / 2 + positive_y_hole_1);

    echo("Positive Y hole 2 center X",
        -inside_length / 2 + positive_y_hole_2);

    echo("Negative Y hole 1 center X",
        -inside_length / 2 + negative_y_hole_1);
    echo("Negative Y hole 1 diameter", negative_y_hole_1_diameter);
    echo("Negative Y hole 2 center X",
        -inside_length / 2 + negative_y_hole_2);
    echo("Negative Y hole 2 diameter", negative_y_hole_2_diameter);
    echo("Negative Y hole spacing", negative_y_hole_spacing);
}

if (ventilation_enabled) {

    echo("Ventilation slot count", vent_slot_count);

    echo("Ventilation open area mm^2",
        vent_slot_count * (
            (vent_slot_length - vent_slot_width)
                * vent_slot_width
            + PI * pow(vent_slot_width / 2, 2)
        )
    );
}