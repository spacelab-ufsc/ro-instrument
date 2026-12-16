#ifndef UART_HPP
#define UART_HPP

#include "drivers/gpio.hpp"
#include <string>
#include <cstring>
#include <cstdint>
#include <cstddef>

using namespace std;

class UART {
    private:
        int fd;
    public:
        UART(const string& device);
        ~UART();

        UART(const UART&) = delete;
        UART& operator = (const UART&) = delete;

        void writeData(const uint8_t* data, size_t size);
        size_t readData(uint8_t* buffer, size_t size);
        
        void receivedData(const uint8_t* buffer, size_t size);
};

#endif