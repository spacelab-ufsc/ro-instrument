#include "max2771_evkit.hpp"
#include <array>

MAX2771_EVKIT::MAX2771_EVKIT(const string& device, uint32_t speed_hz) : spi(device), speed_hz(speed_hz), bits_per_word(8) {
    spi.setMode(SPI_MODE_0);
    spi.setBits(bits_per_word);
    spi.set_max_speed_hz(this->speed_hz);
}

void MAX2771_EVKIT::max2771_write_reg(uint16_t addr, uint32_t value) {
    array<uint8_t, 6> tx {};

    tx[0] = 0x00;
    tx[1] = static_cast<uint8_t>(((addr & 0xFF) << 4) | 0x00);
    tx[2] = static_cast<uint8_t>(((value << 24) & 0xFF));
    tx[3] = static_cast<uint8_t>(((value << 16) & 0xFF));
    tx[4] = static_cast<uint8_t>(((value << 8) & 0xFF));
    tx[5] = static_cast<uint8_t>(value & 0xFF);

    struct spi_ioc_transfer tr = {};
    tr.tx_buf = reinterpret_cast<uintptr_t>(tx.data());
    tr.rx_buf = 0;
    tr.len = static_cast<uint32_t>(tx.size());
    tr.speed_hz = speed_hz;
    tr.bits_per_word = bits_per_word;
    tr.cs_change = 0;

    spi.transfer(&tr, 1);
}

uint32_t MAX2771_EVKIT::max2771_read_reg(uint16_t addr) {
    array<uint8_t, 6> tx {};
    array<uint8_t, 6> rx {};

    tx[0] = 0x00;
    tx[1] = static_cast<uint8_t>(((addr & 0xFF) << 4) | 0x08);
    tx[2] = 0x00;
    tx[3] = 0x00;
    tx[4] = 0x00;
    tx[5] = 0x00;

    struct spi_ioc_transfer tr = {};
    tr.tx_buf = reinterpret_cast<uintptr_t>(tx.data());
    tr.rx_buf = reinterpret_cast<uintptr_t>(rx.data());
    tr.len = static_cast<uint32_t>(tx.size());
    tr.speed_hz = speed_hz;
    tr.bits_per_word = bits_per_word;
    tr.cs_change = 0;

    spi.transfer(&tr, 1);

    uint32_t result = (
        static_cast<uint32_t>(rx[2]) << 24 |
        static_cast<uint32_t>(rx[3]) << 16 |
        static_cast<uint32_t>(rx[4]) <<  8 |
        static_cast<uint32_t>(rx[5])
    );

    return result;
}