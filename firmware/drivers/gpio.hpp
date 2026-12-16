#ifndef GPIO_HPP
#define GPIO_HPP

#include <cstdint>
#include <cstddef>

#define GNSS_BASE_ADDRESS 0x411000000ULL
#define GNSS_REGION_SIZE  4096

using namespace std;

class GPIO {
        private:
                int fd;
                void* mapped_base;
                volatile uint32_t* regs;
                size_t mapped_size;
                size_t region_size;
                size_t base_offset;
        public: 
                GPIO(uint64_t addr, size_t size);
                ~GPIO(); 

                GPIO(const GPIO&) = delete;
                GPIO& operator = (const GPIO&) = delete;

                uint32_t read(size_t offset) const;
                void write(size_t offset, uint32_t value);
};

#endif
