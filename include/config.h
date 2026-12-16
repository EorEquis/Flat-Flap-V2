#pragma once

#include <Arduino.h>

// Hardware pin assignments
constexpr int SERVO_PIN = D5;
constexpr int RELAY_PIN = D6;

// Host Name
constexpr char HOSTNAME[] = "flatflap";

// User-configurable settings and defaults
struct ControllerConfig {
    int openPosition = 0;
    int closePosition = 180;
    int servoMinUs = 544;
    int servoMaxUs = 2400;
    int stepInterval = 15;
    bool reverseDirection = false;
};

// Configuration management
bool validateConfig(const ControllerConfig& config);
bool loadConfig(ControllerConfig& config);
bool saveConfig(const ControllerConfig& config);