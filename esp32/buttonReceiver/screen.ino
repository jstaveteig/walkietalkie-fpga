#include <Arduino_GFX_Library.h>

// lcd pins are dc cs clock and data
// touchscreen stuffhttps://www.lcdwiki.com/res/MSP3218/3.2inch_SPI_Module_MSP3218_User_Manual_EN.pdf#page=3
Arduino_HWSPI screenBus(19, 18, 6, 7, -1);
Arduino_ILI9341 screen(&screenBus, 22, 1);
const uint16_t screenBackground = RGB565(0, 0, 0);
const uint16_t screenForeground = RGB565(255, 154, 48);
uint16_t screenClearRow, buttonRow;
uint32_t lastTouchPoll, lastTransmitTime;
bool screenReady, touchReleased, touchWasDown, touchHeld, transmitActive, buttonOnAir;

void beginTouch() {
    pinMode(0, INPUT_PULLUP);
    for (int pin : {10, 18, 23, 3, 11}) {
        pinMode(pin, OUTPUT);
        digitalWrite(pin, pin == 18 || pin == 23 ? HIGH : LOW);
    }

    // arm the touch interrupt with a serial command
    const uint32_t command = 144u << 16;
    digitalWrite(23, LOW);
    for (uint32_t mask = 1u << 23; mask; mask >>= 1) {
        digitalWrite(11, (command & mask) ? HIGH : LOW);
        delayMicroseconds(2);
        digitalWrite(3, HIGH);
        delayMicroseconds(2);
        digitalWrite(3, LOW);
    }
    digitalWrite(23, HIGH);

    screenReady = screen.begin(16000000);
    screen.setTextWrap(false);
}

void pollTouch() {
    uint32_t now = millis();
    // keep prange button while audio drains
    if (transmitActive && uint32_t(now - lastTransmitTime) > 30) transmitActive = false;
    if (uint32_t(now - lastTouchPoll) < 10) return;
    lastTouchPoll = now;
    // low means the touch panel is pressed
    bool down = digitalRead(0) == LOW;
    // todo:  testen
    if (!down) touchReleased = true;
    // require two pressed reads after first release
    touchHeld = touchReleased && down && touchWasDown;
    touchWasDown = down;
    digitalWrite(10, touchHeld ? HIGH : LOW);
}

void noteTransmit() {
    lastTransmitTime = millis();
    transmitActive = true;
}

void serviceScreen() {
    if (!screenReady) return;
    if (screenClearRow < 240) {
        screen.fillRect(0, screenClearRow, 320, 4, screenBackground);
        screenClearRow += 4;
        if (screenClearRow == 240) {
            screen.setTextSize(1);
            screen.setTextColor(screenForeground);
            screen.setCursor(6, 8);
            screen.print("fpga-walkie-talkie v1.0");
        }
        return;
    }
    bool onAir = touchHeld || transmitActive;
    if (onAir != buttonOnAir) {
        buttonOnAir = onAir;
        buttonRow = 0;
    }
    if (buttonRow >= 212) return;
    // paint four rows between audio updates
    screen.fillRect(0, 28 + buttonRow, 320, 4, onAir ? screenForeground : screenBackground);
    buttonRow += 4;
    if (buttonRow == 212) {
        screen.drawRect(0, 28, 320, 212, screenForeground);
        screen.setTextColor(onAir ? screenBackground : screenForeground);
        screen.setTextSize(3);
        screen.setCursor(88, 122);
        screen.print("TRANSMIT");
    }
}

void printScreenStatus() {
    Serial.printf("screen=%d touch=%d contact=%d\n", screenReady, touchHeld, digitalRead(0) == LOW);
}
