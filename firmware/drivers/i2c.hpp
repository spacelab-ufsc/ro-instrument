#ifndef I2C_HPP
#define I2C_HPP

#include <cstdint>
#include <cstddef>
#include <string>

using namespace std;

class I2C {
    private:
        int fd;
    public:
        I2C(const string& device);
        ~I2C();

        I2C(const I2C&) = delete;
        I2C& operator = (const I2C&) = delete;

        void writeRead(uint16_t addr, const uint8_t* tx_data, size_t tx_size, uint8_t* rx_data, size_t rx_size);
        void writeData(uint16_t addr, const uint8_t* data, size_t size);
};

#endif