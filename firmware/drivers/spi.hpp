#ifndef SPI_HPP
#define SPI_HPP

#include <stdint.h>
#include <string>
#include <cstring>
#include <linux/spi/spidev.h>

using namespace std;

class SPI {
    private:
        int fd;
        struct spi_ioc_transfer spi_tr;
    public:
        SPI(const string& device);
        ~SPI(); 
        int setMode(uint8_t mode);
        int getMode(uint8_t *mode);
        int setBits(uint8_t bits);
        int getBits(uint8_t *bits);
        int set_max_speed_hz(uint32_t max_speed_hz);
        int get_max_speed_hz(uint32_t *max_speed_hz);
        int readData(void *data, uint32_t len);
        int writeData(const void *data, uint32_t len);
        int transfer(struct spi_ioc_transfer *tr, uint32_t num_tr);
};

#endif