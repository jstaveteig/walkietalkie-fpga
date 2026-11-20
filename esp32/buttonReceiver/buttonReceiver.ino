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
    if (length < 4 || length > 83 || data[0] != 54 || data[2] != length - 3) return;
    audioPacket packet = {};
    memcpy(&packet, data, length);
    if (xQueueSend(receiveQueue, &packet, 0) != pdTRUE) droppedPackets++;
}

void sendAudio() {
    if (loopback) {
        if (xQueueSend(receiveQueue, &transmitPacket, 0) != pdTRUE) sendErrors++;
    } else if (esp_now_send(broadcastAddress, (uint8_t *)&transmitPacket,
                            transmitPacket.length + 3) != ESP_OK) sendErrors++;
    sentPackets++;
    transmitPacket.sequence++;
    transmitPacket.length = 0;
}

void setup() {
    Serial.begin(115200);
    Serial1.setRxBufferSize(512);
    Serial1.begin(500000, SERIAL_8N1, 20, 21);
    receiveQueue = xQueueCreate(4, sizeof(audioPacket));
    configASSERT(receiveQueue);
    WiFi.mode(WIFI_STA);
    WiFi.setSleep(false);
    ESP_ERROR_CHECK(esp_wifi_set_channel(1, WIFI_SECOND_CHAN_NONE));
    ESP_ERROR_CHECK(esp_now_init());
    esp_now_peer_info_t peer = {};
    memcpy(peer.peer_addr, broadcastAddress, 6);
    peer.channel = 1;
    peer.ifidx = WIFI_IF_STA;
    ESP_ERROR_CHECK(esp_now_add_peer(&peer));
    ESP_ERROR_CHECK(esp_now_register_recv_cb(receivePacket));
}

void loop() {
    while (Serial1.available()) {
        transmitPacket.samples[transmitPacket.length++] = Serial1.read();
        lastSampleTime = micros();
        if (transmitPacket.length == 80) sendAudio();
    }
    if (transmitPacket.length && uint32_t(micros() - lastSampleTime) > 3000) sendAudio();
    audioPacket packet;
    if (xQueueReceive(receiveQueue, &packet, 0) == pdTRUE) {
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
    }
}
