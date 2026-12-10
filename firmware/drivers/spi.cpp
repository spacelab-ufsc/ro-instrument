#include "spi.hpp"
#include <iostream>
#include <unistd.h>
#include <fcntl.h>
#include <sys/ioctl.h>
#include <sys/types.h>
#include <errno.h>
#include <string.h>

using namespace std;

SPI::SPI(const string& device) : fd(-1) {
    fd = open(device.c_str(), O_RDWR | O_NOCTTY);

    if(fd < 0) {
        throw runtime_error("Error opening SPI: " + string(strerror(errno)));
    }
}

SPI::~SPI() {
    if(fd >= 0) {
        close(fd);
    }
}

int SPI::setMode(uint8_t mode) {
    if(fd == -1) {
        return -1;
    }

    int spi_wr_mode = ioctl(fd, SPI_IOC_WR_MODE, &mode);
    if( spi_wr_mode == -1) {
        throw runtime_error("Error setting mode: " + string(strerror(errno)));
        return -1;
    }

    return 0;
}
        
int SPI::getMode(uint8_t *mode) {
    if(fd == -1) {
        return -1;
    }

    if(!mode) {
        throw runtime_error("Parameter error: " + string(strerror(errno)));
        return -1;
    }

    int spi_rd_mode = ioctl(fd, SPI_IOC_RD_MODE, mode);
    if(spi_rd_mode == -1) {
        throw runtime_error("Error getting mode: " + string(strerror(errno)));
        return -1;
    }

    return 0;
}

int SPI::setBits(uint8_t bits) {
    if(fd == -1) {
        return -1;
    }

    int spi_wr_bits = ioctl(fd, SPI_IOC_WR_BITS_PER_WORD, &bits);
    if(spi_wr_bits == -1) {
        throw runtime_error("Error setting bits: " + string(strerror(errno)));
        return -1;
    }

    spi_tr.bits_per_word = bits;
    return 0;
}

int SPI::getBits(uint8_t *bits) {
    if(fd == -1) {
        return -1;
    }

    if(!bits) {
        throw runtime_error("Parameter error: " + string(strerror(errno)));
        return -1;
    }

    int spi_rd_bits = ioctl(fd, SPI_IOC_RD_BITS_PER_WORD, bits);
    if(spi_rd_bits == -1) {
        throw runtime_error("Error getting bits: " + string(strerror(errno)));
        return -1;
    }

    return 0;
}

int SPI::set_max_speed_hz(uint32_t max_speed_hz) {
    if(fd == -1) {
        return -1;
    }

    int spi_wr_max_speed = ioctl(fd, SPI_IOC_WR_MAX_SPEED_HZ, &max_speed_hz);
    if(spi_wr_max_speed == -1) {
        throw runtime_error("Error setting max speed: " + string(strerror(errno)));
        return -1;
    }

    spi_tr.speed_hz = max_speed_hz;
    return 0;

}

int SPI::get_max_speed_hz(uint32_t *max_speed_hz) {
    if(fd == -1) {
        return -1;
    }

    if(!max_speed_hz) {
        throw runtime_error("Parameter error: " + string(strerror(errno)));
        return -1;
    }

    int spi_rd_max_speed = ioctl(fd, SPI_IOC_RD_BITS_PER_WORD, max_speed_hz);
    if(spi_rd_max_speed == -1) {
        throw runtime_error("Error getting max_speed: " + string(strerror(errno)));
        return -1;
    }

    return 0;
}

int SPI::readData(void *data, uint32_t len) {
    int ret;

    if(fd == -1) {
        return -1;
    }

    if(!data) {
        throw runtime_error("Parameter error: " + string(strerror(errno)));
        return -1;
    }

    spi_tr.tx_buf = (uintptr_t)NULL;
    spi_tr.rx_buf = (uintptr_t)data;
    spi_tr.len = len;
    
    ret = ioctl(fd, SPI_IOC_MESSAGE(1), &spi_tr);
    if(ret < 1) {
        throw runtime_error("Error can't read message: " + string(strerror(errno)));
        return -1;
    }

    return ret;
}

int SPI::writeData(const void *data, uint32_t len) {
    int ret;

    if(fd == -1) {
        return -1;
    }

    if(!data) {
        throw runtime_error("Parameter error: " + string(strerror(errno)));
        return -1;
    }

    spi_tr.tx_buf = (uintptr_t)data;
    spi_tr.rx_buf = (uintptr_t)NULL;
    spi_tr.len = len;
    
    ret = ioctl(fd, SPI_IOC_MESSAGE(1), &spi_tr);
    if(ret < 1) {
        throw runtime_error("Error can't write message: " + string(strerror(errno)));
        return -1;
    }

    return ret;
}

int SPI::transfer(struct spi_ioc_transfer *tr, uint32_t num_tr) {
    int ret;

    if(fd == -1){
        return -1;
    }

    if(!tr) {
        throw runtime_error("Parameter error: " + string(strerror(errno)));
        return -1;
    }


    ret = ioctl(fd, SPI_IOC_MESSAGE(num_tr), tr);
    if( ret < 1 )
    {
        throw runtime_error("Error can't transfer: " + string(strerror(errno)));
        return -1;
    }


    return ret;
}