#include "esp.hpp"
//#include <cstring>

ESP::ESP(const string& device) : uart(device) {
}

void ESP::sendData(const string& data) {
    uart.writeData(reinterpret_cast<const uint8_t*>(data.data()), data.size());
}

string ESP::receiveData() {
    uint8_t buffer[128];
    size_t received = uart.readData(buffer, sizeof(buffer));
    return string(reinterpret_cast<const char*>(buffer), received);
}

/*ESP::ESP(I2C& i2c, uint16_t addr) : i2c(i2c), addr(addr) {
}

void ESP::readData(uint8_t mem_addr, uint8_t* data, size_t size) {
    i2c.writeRead(addr, &mem_addr, sizeof(mem_addr), data, size);
}

void ESP::writeData(uint8_t mem_addr, const uint8_t* data, size_t size) {
    size_t total_size = size + 1;
    uint8_t* buffer = new uint8_t[total_size];
    buffer[0] = mem_addr;
    if(size > 0 && data != nullptr) {
        memcpy(buffer + 1, data, size);
    }

    i2c.writeData(addr, buffer, total_size);

    delete[] buffer;
}*/