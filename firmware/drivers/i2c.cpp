#include "i2c.hpp"
#include <linux/i2c-dev.h>
#include <linux/i2c.h>
#include <sys/ioctl.h>
#include <fcntl.h>
#include <unistd.h>
#include <cerrno>
#include <cstring>
#include <stdexcept>

I2C::I2C(const std::string& device) : fd(-1) {
    fd = open(device.c_str(), O_RDWR);

    if (fd < 0) {
        throw std::runtime_error(
            "Error opening I2C: " + std::string(std::strerror(errno))
        );
    }
}

I2C::~I2C() {
    if (fd >= 0) {
        close(fd);
    }    
}

void I2C::writeRead(uint16_t addr, const uint8_t* tx_data, size_t tx_size, uint8_t* rx_data, size_t rx_size) {
    if(tx_size > 0 && tx_data == nullptr) {
        throw invalid_argument("Invalid I2C TX buffer");
    }

    if(rx_size > 0 && rx_data == nullptr) {
        throw invalid_argument("Invalid I2C RX buffer");
    }

    if(addr == 0x7F) {
        throw invalid_argument("Invalid 7-bit I2C address");
    }

    if(tx_size == 0 || rx_size == 0) {
        throw invalid_argument("TX and RX sizes must be nonzero");
    }

    struct i2c_msg msgs[2] = {};
    msgs[0].addr = addr;
    msgs[0].flags = 0;
    msgs[0].len = static_cast<__u16>(tx_size);
    msgs[0].buf = const_cast<__u8*>(tx_data);
    msgs[1].addr = addr;
    msgs[1].flags = I2C_M_RD;
    msgs[1].len = static_cast<__u16>(rx_size);
    msgs[1].buf = const_cast<__u8*>(rx_data);

    struct i2c_rdwr_ioctl_data transaction = {};
    transaction.msgs = msgs;
    transaction.nmsgs = 2;

    int result;
    result = ioctl(fd, I2C_RDWR, &transaction);
    if(result < 0) {
        throw runtime_error("I2C write/read error: " + string(strerror(errno)));
    }
    if(result != 2) {
        throw runtime_error("Incomplete I2C transaction");
    }
}

void I2C::writeData(uint16_t addr, const uint8_t* data, size_t size) {
    if(data == nullptr || size == 0) {
        throw invalid_argument("Invalid I2C TX buffer");
    }

    if(addr == 0x7F) {
        throw invalid_argument("Invalid 7-bit I2C address");
    }

    struct i2c_msg msgs = {};
    msgs.addr = addr;
    msgs.flags = 0;
    msgs.len = static_cast<__u16>(size);
    msgs.buf = const_cast<__u8*>(data);

    struct i2c_rdwr_ioctl_data transaction = {};
    transaction.msgs = &msgs;
    transaction.nmsgs = 1;

    int result;
    result = ioctl(fd, I2C_RDWR, &transaction);
    if(result < 0) {
        throw runtime_error("I2C write/read error: " + string(strerror(errno)));
    }
    if(result != 2) {
        throw runtime_error("Incomplete I2C transaction");
    }
}