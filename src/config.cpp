#include "config.h"
#include <LittleFS.h>

namespace {
    const char* CONFIG_FILE = "/settings.cfg";
    const char* TEMP_FILE = "/settings.tmp";
}


bool validateConfig(const ControllerConfig& config) {
    return
        config.openPosition >= 0 &&
        config.openPosition <= 180 &&

        config.closePosition >= 0 &&
        config.closePosition <= 180 &&

        config.openPosition != config.closePosition &&

        config.servoMinUs >= 400 &&
        config.servoMinUs <= 1500 &&

        config.servoMaxUs >= 1500 &&
        config.servoMaxUs <= 2600 &&

        config.servoMinUs < config.servoMaxUs &&

        config.stepInterval >= 1 &&
        config.stepInterval <= 1000;
}


bool loadConfig(ControllerConfig& config) {
    File file = LittleFS.open(CONFIG_FILE, "r");

    if (!file) {
        return false;
    }

    ControllerConfig loaded;
    int reverse = 0;

    String contents = file.readString();
    file.close();

    int count = sscanf(
        contents.c_str(),
        "%d,%d,%d,%d,%d,%d",
        &loaded.openPosition,
        &loaded.closePosition,
        &loaded.servoMinUs,
        &loaded.servoMaxUs,
        &loaded.stepInterval,
        &reverse
    );

    if (count != 6 || (reverse != 0 && reverse != 1)) {
        return false;
    }

    loaded.reverseDirection = (reverse == 1);

    if (!validateConfig(loaded)) {
        return false;
    }

    config = loaded;

    return true;
}


bool saveConfig(const ControllerConfig& config) {
    if (!validateConfig(config)) {
        return false;
    }

    File file = LittleFS.open(TEMP_FILE, "w");

    if (!file) {
        return false;
    }

    char buffer[96];

    int length = snprintf(
        buffer,
        sizeof(buffer),
        "%d,%d,%d,%d,%d,%d\n",
        config.openPosition,
        config.closePosition,
        config.servoMinUs,
        config.servoMaxUs,
        config.stepInterval,
        config.reverseDirection ? 1 : 0
    );

    bool written =
        length > 0 &&
        length < static_cast<int>(sizeof(buffer)) &&
        file.write(
            reinterpret_cast<const uint8_t*>(buffer),
            length
        ) == static_cast<size_t>(length);

    file.close();

    if (!written) {
        LittleFS.remove(TEMP_FILE);
        return false;
    }

    if (!LittleFS.rename(TEMP_FILE, CONFIG_FILE)) {
        LittleFS.remove(TEMP_FILE);
        return false;
    }

    return true;
}