#include "gpio.hpp"
#include <iostream>
#include <stdexcept>
#include <cstring>
#include <cerrno>
#include <fcntl.h>
#include <unistd.h>
#include <sys/mman.h>

GPIO::GPIO(uint64_t addr, size_t size) : fd(-1), mapped_base(MAP_FAILED), regs(nullptr), mapped_size(0), region_size(size), base_offset(0) {
    if(size == 0) {
        throw invalid_argument("Invalid MMIO region size");
    }

    long page_size = sysconf(_SC_PAGE_SIZE);
    if(page_size <= 0) {
        throw runtime_error("Unable to obtain page size");
    }

    uint64_t final_addr = addr - (addr % page_size);
    base_offset = addr - final_addr;
    mapped_size = base_offset + size;
    mapped_size = ((mapped_size + page_size - 1) / page_size) * page_size;

    fd = open("/dev/mem", O_RDWR | O_SYNC);
    
    if(fd < 0) {
        throw runtime_error("Error opening /dev/mem" + string(strerror(errno)));
    }

    mapped_base = mmap(nullptr, mapped_size, PROT_READ | PROT_WRITE, MAP_SHARED, fd, static_cast<off_t>(final_addr));

    if(mapped_base == MAP_FAILED) {
        close(fd);
        fd = -1;
        throw runtime_error("Error mapping physical memory: " + string(strerror(errno)));
    }

    regs = reinterpret_cast<volatile uint32_t*>(static_cast<uint8_t*>(mapped_base) + base_offset);
}

GPIO::~GPIO() {
    if(mapped_base != MAP_FAILED) {
        munmap(mapped_base, mapped_size);        
    }

    if(fd >= 0) {
        close(fd);
    }
}

uint32_t GPIO::read(size_t offset) const {
    if(offset % 4 != 0 || offset + sizeof(uint32_t) > region_size) {
        throw out_of_range("Invalid MMIO read offset");
    }

    return regs[offset / 4];
}

void GPIO::write(size_t offset, uint32_t value) {
    if(offset % 4 != 0 || offset + sizeof(uint32_t) > region_size) {
        throw out_of_range("Invalid MMIO read offset");
    }
    regs[offset / 4] = value;
}