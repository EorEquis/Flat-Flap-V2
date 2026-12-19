# FlatFlap V2

A motorized telescope cover and flat-field calibration panel in a single assembly, developed for TriStar Observatory.

FlatFlap V2 is a complete redesign of the original FlatFlap, featuring a parametric 3D-printed mechanical assembly, an ESP8266-based network controller, a browser-based control interface, and native ASCOM integration.

## Features

- Motorized telescope cover
- Integrated electroluminescent (EL) flat-field panel
- Parametric 3D-printed mechanical design
- Dual-arm cover support
- Adjustable servo travel and movement speed
- Independent cover and panel operation
- Wi-Fi connectivity
- Browser-based control interface
- Password-protected configuration interface
- Persistent controller configuration
- HTTP API for external control and automation
- ASCOM CoverCalibrator V2 driver available separately

## Hardware

The controller is built around readily available components.

| Component | Description |
| --- | --- |
| Microcontroller | ESP8266 NodeMCU |
| Servo | High-torque positional servo |
| Calibration panel | Electroluminescent panel |
| Panel inverter | 12V DC EL inverter |
| Relay | 5V relay module |
| Power supply | 12V DC |
| Voltage regulator | 12V to 5V DC buck converter, L7805CV or similar |
| Mechanical assembly | 3D-printed telescope mounting ring, cover, servo housing and support arms |

### Default Pin Assignments 

| Function | NodeMCU Pin | GPIO |
| --- | --- | --- |
| Servo signal | D5 | GPIO14 |
| Panel relay | D6 | GPIO12 |

Pin assignments can be modified in `include/config.h`.

## Mechanical Design

The FlatFlap V2 mechanical assembly is designed in OpenSCAD, with the intention of supporting a variety of telescope dimensions through configurable parameters.

The design incorporates:

- Adjustable telescope mounting ring
- Integrated servo housing
- Driven and passive support arms
- Bearing-supported passive arm
- Adjustable cover mounting positions
- Integrated EL panel mounting
- Removable telescope attachment

The original implementation was developed for a Stellarvue SV80ST refractor.

### 3D Printing Files and Customization

The [`3D Files`](3D%20Files) directory contains ready-to-print STL files **and the OpenSCAD source files** used to generate them:

- [`3D Files/FlatFlap`](3D%20Files/FlatFlap) — sample STL parts sized for the **Stellarvue SV80ST**, plus [`SCAD_FlatFlap_V2_Beta_01.scad`](3D%20Files/FlatFlap/SCAD_FlatFlap_V2_Beta_01.scad) for customizing the mounting ring, cover, arms, and related parts.  The design should permit sizes down to ~70mm, and a maximum size limited only by your printer's build volume.
- [`3D Files/Enclosure`](3D%20Files/Enclosure) — sample controller enclosure and lid STLs sized for the components used in this build, plus [`FlatFlap_V2_Controller_Enclosure_rev2.scad`](3D%20Files/Enclosure/FlatFlap_V2_Controller_Enclosure_rev2.scad) for customizing the enclosure.

If your telescope or controller hardware differs from the sample build, open the corresponding `.scad` file in [OpenSCAD](https://openscad.org/), adjust the available parameters to suit your dimensions, render the parts, and export new STLs for printing. The supplied STL files are examples, not the only supported dimensions.

## Firmware

The firmware is developed using PlatformIO and the Arduino framework for the ESP8266.

### Building and Uploading

1. Clone this repository.
2. Open the project in PlatformIO.
3. Copy `include/secrets.h.example` to `include/secrets.h`.
4. Enter your Wi-Fi credentials and configuration interface credentials.
5. Build and upload the firmware.
6. Build and upload the LittleFS filesystem image.
7. Restart the controller.

The controller's assigned IP address is reported through the serial monitor at 115200 baud.

The default network hostname is `flatflap`.

**Note:** Uploading a new filesystem image will overwrite the existing filesystem, including saved controller settings. Normal firmware uploads preserve the filesystem.

## Web Interface

The controller hosts its own web interface. No additional server or software is required.

| Page | Description |
| --- | --- |
| `/` | Cover and calibration panel controls |
| `/config` | Password-protected controller configuration |

Access the interface using the controller's hostname or IP address.

## Configuration

The following parameters can be configured through the web interface.

| Parameter | Default | Description |
| --- | --- | --- |
| Open position | 0° | Servo position when the cover is open |
| Close position | 180° | Servo position when the cover is closed |
| Minimum pulse width | 544 µs | Minimum servo pulse width |
| Maximum pulse width | 2400 µs | Maximum servo pulse width |
| Step interval | 15 ms | Time between one-degree movement increments |
| Reverse direction | Disabled | Reverses servo movement direction |

Configuration is stored in LittleFS and retained across restarts.

Changes require a controller restart to take effect.

The controller initializes with the cover closed and the calibration panel off.

Servo positions and pulse widths should be adjusted to suit the mechanical assembly before normal operation.

## HTTP API

FlatFlap V2 provides a lightweight HTTP API for integration with external applications and observatory automation systems.

### Control Endpoints

| Method | Endpoint | Description |
| --- | --- | --- |
| POST | `/api/cover/open` | Open the cover |
| POST | `/api/cover/close` | Close the cover |
| POST | `/api/cover/stop` | Halt cover movement |
| POST | `/api/panel/on` | Turn the calibration panel on |
| POST | `/api/panel/off` | Turn the calibration panel off |
| GET | `/api/status` | Retrieve controller status |

Control commands return a JSON response indicating whether the command was accepted.

```json
{
    "success": true,
    "message": "Open command accepted"
}
```

Cover movement is asynchronous. Command acceptance does not indicate that movement has completed.

### Status Endpoint

`GET /api/status`

Example response:

```json
{
    "success": true,
    "cover": {
        "state": "closed"
    },
    "panel": {
        "on": false
    }
}
```

Possible cover states:

| State | Description |
| --- | --- |
| `open` | Opening movement completed |
| `closed` | Closing movement completed |
| `moving` | Cover movement in progress |
| `unknown` | Cover stopped between configured endpoints |

Cover status is derived from the controller's movement state rather than physical position sensors.

Panel status reflects the relay output state.

### Configuration Endpoints

| Method | Endpoint | Description |
| --- | --- | --- |
| GET | `/api/config` | Retrieve saved configuration |
| POST | `/api/config` | Save controller configuration |

Configuration endpoints require HTTP Basic authentication.

Control and status endpoints do not require authentication. The controller is intended for use on a trusted local network.

## ASCOM Integration

A native Windows ASCOM CoverCalibrator V2 driver is available in a separate repository.

[FlatFlap V2 ASCOM Driver](https://github.com/EorEquis/Flat-Flap-V2-ASCOM-Driver)

[Download ASCOM Driver](https://github.com/EorEquis/Flat-Flap-V2-ASCOM-Driver/releases/latest)

The driver provides:

- Network-based device control
- Asynchronous cover movement
- Cover position and movement reporting
- Cover movement halt
- Independent calibration panel control
- Configurable controller hostname or IP address
- ASCOM trace logging

The driver requires ASCOM Platform 7 or later and has been tested with physical FlatFlap V2 hardware using NINA.

ASCOM Conform Universal validation completed with zero errors, warnings or issues.

## Repository Structure

```text
Flat-Flap-V2/
├── 3D Files/
│   ├── FlatFlap/          # Sample telescope-cover STLs and parametric SCAD
│   └── Enclosure/         # Sample controller-case STLs and parametric SCAD
├── include/
│   ├── config.h
│   └── secrets.h.example
├── src/
│   ├── config.cpp
│   └── main.cpp
├── web/
│   ├── app.js
│   ├── config.html
│   ├── config.js
│   ├── index.html
│   └── style.css
├── platformio.ini
└── README.md
```

## Troubleshooting

| Symptom | Check |
| --- | --- |
| Controller does not connect to Wi-Fi | Verify credentials in `secrets.h` and check serial output. |
| Web interface returns 404 | Verify that the LittleFS filesystem image has been uploaded. |
| Cover does not move | Check servo power, signal connection and configuration. |
| Cover moves in the wrong direction | Adjust the reverse direction setting. |
| Cover does not fully open or close | Adjust servo positions and pulse widths. |
| Panel does not illuminate | Check relay operation, inverter power and EL panel connections. |
| Configuration changes have no effect | Restart the controller after saving. |
| ASCOM driver cannot connect | Verify the controller address and web interface accessibility. |

## Related Projects

- [FlatFlap V2 ASCOM Driver](https://github.com/EorEquis/Flat-Flap-V2-ASCOM-Driver)
- [ASCOM Standards](https://ascom-standards.org/)
- [PlatformIO](https://platformio.org/)
- [OpenSCAD](https://openscad.org/)

## Support

Report issues through the GitHub [Issues](https://github.com/EorEquis/Flat-Flap-V2/issues) page.

## Author

Gordon W. Boulton.  AI used to generate some code.
[TriStar Observatory](https://tristarobservatory.com)
