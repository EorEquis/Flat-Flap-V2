#include <Arduino.h>
#include <ESP8266WiFi.h>
#include <ESP8266WebServer.h>
#include <LittleFS.h>
#include <Servo.h>

#include "secrets.h"
#include "config.h"

ESP8266WebServer server(80);
Servo flap;

// Controller configuration
ControllerConfig activeConfig;
ControllerConfig savedConfig;

// Movement state
int currentPosition = 0;
int targetPosition = 0;

bool moving = false;

unsigned long lastStepTime = 0;

void moveCover(int position);
void writeServoPosition(int position);

// --------------------------------------------------
// API responses
// --------------------------------------------------

void sendResponse(
    const char* message,
    bool success = true,
    int statusCode = 200
) {
    Serial.println(message);

    String response = "{\"success\":";
    response += success ? "true" : "false";
    response += ",\"message\":\"";
    response += message;
    response += "\"}";

    server.send(statusCode, "application/json", response);
}


// --------------------------------------------------
// Authentication
// --------------------------------------------------

bool requireAuthentication() {
    if (server.authenticate(ADMIN_USERNAME, ADMIN_PASSWORD)) {
        return true;
    }

    server.requestAuthentication(
        BASIC_AUTH,
        "FlatFlap V2 Configuration"
    );

    return false;
}


// --------------------------------------------------
// Cover control
// --------------------------------------------------

void handleClose() {
    moveCover(activeConfig.closePosition);
    sendResponse("Close command accepted");
}


void handleOpen() {
    moveCover(activeConfig.openPosition);
    sendResponse("Open command accepted");
}


void handleStop() {
    moving = false;
    targetPosition = currentPosition;

    sendResponse("Cover stopped");
}


void moveCover(int position) {
    targetPosition = position;
    moving = (currentPosition != targetPosition);
    lastStepTime = millis();
}


void updateCover() {
    if (!moving) {
        return;
    }

    unsigned long now = millis();

    if (now - lastStepTime <
        static_cast<unsigned long>(activeConfig.stepInterval)) {
        return;
    }

    lastStepTime = now;

    if (currentPosition < targetPosition) {
        currentPosition++;
    } else if (currentPosition > targetPosition) {
        currentPosition--;
    }

    writeServoPosition(currentPosition);

    if (currentPosition == targetPosition) {
        moving = false;

        if (currentPosition == activeConfig.openPosition) {
            Serial.println("Cover open");
        } else if (
            currentPosition == activeConfig.closePosition
        ) {
            Serial.println("Cover closed");
        }
    }
}


void writeServoPosition(int position) {
    flap.write(activeConfig.reverseDirection
        ? 180 - position
        : position);
}


// --------------------------------------------------
// Panel control
// --------------------------------------------------

void handlePanelOn() {
    digitalWrite(RELAY_PIN, HIGH);
    sendResponse("Panel on");
}


void handlePanelOff() {
    digitalWrite(RELAY_PIN, LOW);
    sendResponse("Panel off");
}


// --------------------------------------------------
// Controller status
// --------------------------------------------------

void handleStatus() {
    // Report movement-loop state, not measured servo position.
    const char* coverState = "unknown";

    if (moving) {
        coverState = "moving";
    } else if (currentPosition == activeConfig.openPosition) {
        coverState = "open";
    } else if (currentPosition == activeConfig.closePosition) {
        coverState = "closed";
    }

    bool panelOn = digitalRead(RELAY_PIN) == HIGH;

    String response = "{\"success\":true,\"cover\":{\"state\":\"";
    response += coverState;
    response += "\"},\"panel\":{\"on\":";
    response += panelOn ? "true" : "false";
    response += "}}";

    server.sendHeader("Cache-Control", "no-store");
    server.send(200, "application/json", response);
}


// --------------------------------------------------
// Configuration API
// --------------------------------------------------

void handleGetConfig() {
    if (!requireAuthentication()) {
        return;
    }

    String response = "{";

    response += "\"openPosition\":";
    response += savedConfig.openPosition;

    response += ",\"closePosition\":";
    response += savedConfig.closePosition;

    response += ",\"servoMinUs\":";
    response += savedConfig.servoMinUs;

    response += ",\"servoMaxUs\":";
    response += savedConfig.servoMaxUs;

    response += ",\"stepInterval\":";
    response += savedConfig.stepInterval;

    response += ",\"reverseDirection\":";
    response += savedConfig.reverseDirection
        ? "true"
        : "false";

    response += "}";

    server.sendHeader("Cache-Control", "no-store");
    server.send(200, "application/json", response);
}


bool readIntegerArgument(const char* name, int& value) {
    if (!server.hasArg(name)) {
        return false;
    }

    String argument = server.arg(name);

    if (argument.length() == 0 || argument.length() > 5) {
        return false;
    }

    for (unsigned int i = 0; i < argument.length(); i++) {
        if (argument[i] < '0' || argument[i] > '9') {
            return false;
        }
    }

    value = argument.toInt();

    return true;
}


void handleSaveConfig() {
    if (!requireAuthentication()) {
        return;
    }

    ControllerConfig requested;

    if (
        !readIntegerArgument(
            "openPosition", requested.openPosition
        ) ||
        !readIntegerArgument(
            "closePosition", requested.closePosition
        ) ||
        !readIntegerArgument(
            "servoMinUs", requested.servoMinUs
        ) ||
        !readIntegerArgument(
            "servoMaxUs", requested.servoMaxUs
        ) ||
        !readIntegerArgument(
            "stepInterval", requested.stepInterval
        )
    ) {
        sendResponse("Invalid or missing configuration value",
                     false, 400);
        return;
    }

    String reverse = server.arg("reverseDirection");

    if (reverse != "0" && reverse != "1") {
        sendResponse("Invalid reverse direction value",
                     false, 400);
        return;
    }

    requested.reverseDirection = (reverse == "1");

    if (!validateConfig(requested)) {
        sendResponse("Configuration values are out of range or conflicting",
                     false, 400);
        return;
    }

    if (!saveConfig(requested)) {
        sendResponse("Unable to save configuration",
                     false, 500);
        return;
    }

    savedConfig = requested;

    sendResponse("Configuration saved. Restart controller to apply.");
}


// --------------------------------------------------
// Configuration page
// --------------------------------------------------

void serveProtectedFile(
    const char* path,
    const char* contentType
) {
    if (!requireAuthentication()) {
        return;
    }

    File file = LittleFS.open(path, "r");

    if (!file) {
        server.send(404, "text/plain", "File not found");
        return;
    }

    server.sendHeader("Cache-Control", "no-store");
    server.streamFile(file, contentType);
    file.close();
}


// --------------------------------------------------
// Setup
// --------------------------------------------------

void setup() {
    // Initialize relay OFF
    digitalWrite(RELAY_PIN, LOW);
    pinMode(RELAY_PIN, OUTPUT);

    // Keep servo inactive until configuration is loaded
    pinMode(SERVO_PIN, INPUT);

    Serial.begin(115200);
    Serial.println();
    Serial.println("FlatFlap V2 starting...");

    // Initialize filesystem
    if (!LittleFS.begin()) {
        Serial.println("ERROR: LittleFS mount failed");
        return;
    }

    Serial.println("LittleFS mounted");

    // Load persistent configuration
    if (loadConfig(savedConfig)) {
        Serial.println("Configuration loaded");
    } else {
        Serial.println("Using default configuration");
    }

    activeConfig = savedConfig;

    // Initialize servo and close cover
    flap.attach(
        SERVO_PIN,
        activeConfig.servoMinUs,
        activeConfig.servoMaxUs
    );

    writeServoPosition(activeConfig.closePosition);

    currentPosition = activeConfig.closePosition;
    targetPosition = activeConfig.closePosition;

    delay(2000);

    Serial.println("Cover initialized");

    // Connect to Wi-Fi
    WiFi.mode(WIFI_STA);
    WiFi.hostname(HOSTNAME);
    WiFi.begin(WIFI_SSID, WIFI_PASSWORD);

    Serial.print("Connecting to Wi-Fi");

    while (WiFi.status() != WL_CONNECTED) {
        delay(500);
        Serial.print(".");
    }

    Serial.println();
    Serial.println("Wi-Fi connected");
    Serial.print("IP address: ");
    Serial.println(WiFi.localIP());

    // Controller status endpoint
    server.on("/api/status", HTTP_GET, handleStatus);

    // Cover API endpoints
    server.on("/api/cover/open", HTTP_POST, handleOpen);
    server.on("/api/cover/close", HTTP_POST, handleClose);
    server.on("/api/cover/stop", HTTP_POST, handleStop);

    // Panel API endpoints
    server.on("/api/panel/on", HTTP_POST, handlePanelOn);
    server.on("/api/panel/off", HTTP_POST, handlePanelOff);

    // Authenticated configuration API
    server.on("/api/config", HTTP_GET, handleGetConfig);
    server.on("/api/config", HTTP_POST, handleSaveConfig);

    // Authenticated configuration page
    server.on("/config", HTTP_GET, []() {
        serveProtectedFile("/config.html", "text/html");
    });

    server.on("/config.html", HTTP_GET, []() {
        serveProtectedFile("/config.html", "text/html");
    });

    server.on("/config.js", HTTP_GET, []() {
        serveProtectedFile(
            "/config.js",
            "application/javascript"
        );
    });

    // Public control page
    server.on("/", HTTP_GET, []() {
        File file = LittleFS.open("/index.html", "r");

        if (!file) {
            server.send(404, "text/plain", "File not found");
            return;
        }

        server.streamFile(file, "text/html");
        file.close();
    });

    server.serveStatic(
        "/style.css", LittleFS, "/style.css"
    );

    server.serveStatic(
        "/app.js", LittleFS, "/app.js"
    );

    server.begin();

    Serial.println("Web server started");
}


// --------------------------------------------------
// Main loop
// --------------------------------------------------

void loop() {
    server.handleClient();
    updateCover();
}