#ifndef ESP_HPP
#define ESP_HPP

#include "drivers/uart.hpp"
//#include "drivers/i2c.hpp"

using namespace std;

class ESP {
    private:
        UART uart;
        /*I2C& i2c;
        uint16_t addr;*/
    public:
        explicit ESP(const string& device);
        void sendData(const string& data);
        string receiveData();
        /*explicit ESP(I2C& i2c, uint16_t addr);
        void readData(uint8_t mem_addr, uint8_t* data, size_t size);
        void writeData(uint8_t mem_addr, const uint8_t* data, size_t size);*/
};

#endif