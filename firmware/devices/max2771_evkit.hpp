#ifndef MAX2771_EVKIT_HPP
#define MAX2771_EVKIT_HPP

#include "drivers/spi.hpp"

class MAX2771_EVKIT {
    private:
        SPI spi;
        uint32_t speed_hz;
        uint8_t bits_per_word;
    public:
        explicit MAX2771_EVKIT(const string& device, uint32_t speed_hz);
        void max2771_write_reg(uint16_t addr, uint32_t value);
        uint32_t max2771_read_reg(uint16_t addr);
};

#endif