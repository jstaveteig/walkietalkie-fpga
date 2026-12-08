#include <WiFi.h>
#include <esp_now.h>
#include <esp_wifi.h>
#include <freertos/queue.h>

struct audioPacket {
    uint8_t magic, sequence, length, samples[80];
};

uint8_t broadcastAddress[6] = {255, 255, 255, 255, 255, 255};
QueueHandle_t receiveQueue;
audioPacket transmitPacket = {54, 0, 0, {}};
uint32_t lastSampleTime, sentPackets, receivedPackets, sendErrors;
volatile uint32_t droppedPackets;
bool loopback;

void receivePacket(const esp_now_recv_info_t *info, const uint8_t *data, int length) {
    // check the marker and exact payload size
    if (length < 4 || length > int(sizeof(audioPacket))) return;
    if (data[0] != 54 || data[2] != length - 3) return;
    audioPacket packet = {};
    memcpy(&packet, data, length);
    // pass received packets to the main loop
    if (xQueueSend(receiveQueue, &packet, 0) != pdTRUE) droppedPackets++;
}

void sendAudio() {
    noteTransmit();
    // radio sends the header and used samples
    bool sent;
    if (loopback) {
        sent = xQueueSend(receiveQueue, &transmitPacket, 0) == pdTRUE;
    } else {
        sent = esp_now_send(broadcastAddress, (uint8_t *)&transmitPacket,
                            transmitPacket.length + 3) == ESP_OK;
    }
    if (!sent) sendErrors++;
    sentPackets++;
    transmitPacket.sequence++;
    transmitPacket.length = 0;
}

void setup() {
    Serial.begin(115200);
    beginTouch();
    Serial1.setRxBufferSize(512);
    Serial1.begin(500000, SERIAL_8N1, 20, 21);
    receiveQueue = xQueueCreate(4, sizeof(audioPacket));
    configASSERT(receiveQueue);
    WiFi.mode(WIFI_STA);
    WiFi.setSleep(false);
    // both radios use the same wifi channel
    ESP_ERROR_CHECK(esp_wifi_set_channel(1, WIFI_SECOND_CHAN_NONE));
    ESP_ERROR_CHECK(esp_now_init());
    esp_now_peer_info_t peer = {};
    memcpy(peer.peer_addr, broadcastAddress, sizeof(broadcastAddress));
    peer.channel = 1;
    peer.ifidx = WIFI_IF_STA;
    ESP_ERROR_CHECK(esp_now_add_peer(&peer));
    ESP_ERROR_CHECK(esp_now_register_recv_cb(receivePacket));
}

void loop() {
    pollTouch();
    while (Serial1.available()) {
        // append a sample and advance the count
        transmitPacket.samples[transmitPacket.length++] = Serial1.read();
        lastSampleTime = micros();
        if (transmitPacket.length == sizeof(transmitPacket.samples)) sendAudio();
    }
    // flush a short packet after three milliseconds
    if (transmitPacket.length && uint32_t(micros() - lastSampleTime) > 3000) sendAudio();
    audioPacket packet;
    if (xQueueReceive(receiveQueue, &packet, 0) == pdTRUE) {
        // send playback bytes to the fpga
        Serial1.write(packet.samples, packet.length);
        receivedPackets++;
    }
    if (Serial.available()) {
        int inputValue = Serial.read();
        if (inputValue == 'l') loopback = !loopback;
        if (inputValue == '?' || inputValue == 'l')
            Serial.printf("mode=%s tx=%lu rx=%lu errors=%lu drops=%lu\n",
                          loopback ? "loopback" : "wireless",
                          (unsigned long)sentPackets, (unsigned long)receivedPackets,
                          (unsigned long)sendErrors, (unsigned long)droppedPackets);
        if (inputValue == '?') printScreenStatus();
    }
    serviceScreen();
}
