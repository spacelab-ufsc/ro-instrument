#include "uart.hpp"
#include <iostream>
#include <string>
#include <cstring>
#include <cerrno>
#include <stdexcept>
#include <unistd.h>
#include <fcntl.h> 

UART::UART(const string& device) : fd(-1) {
    fd = open(device.c_str(), O_RDWR | O_NOCTTY);

    if(fd < 0) {
        throw runtime_error("Error opening UART: " + string(strerror(errno)));
    }
}

UART::~UART() {
    if(fd >= 0) {
        close(fd);
    }
}

void UART::writeData(const uint8_t* data, size_t size) {
    size_t total = 0;

    while(total < size) {
        ssize_t written  = write(fd, data + total, size - total);

        if(written < 0) {
            if(errno == EINTR) {
                continue;
            }

            throw runtime_error("Error transmitting the data");
        }

        if(written == 0) {
            throw runtime_error("No data transmitted");
        }

        total += static_cast<size_t>(written);;
    }
}

size_t UART::readData(uint8_t* buffer, size_t size) {
    while(true) {
        ssize_t received = read (fd, buffer, size);

        if(received < 0) {
            if(errno == EINTR) {
                continue;
            }
            
            throw runtime_error("Error receiving the data");
        }

        return static_cast<size_t>(received);
    }
}

void UART::receivedData(const uint8_t* buffer, size_t size) {
    if(size == 0) {
        return;
    }

    cout << "Message received: " << endl;

    for(size_t i = 0; i < size; i++) {
        cout << static_cast<char>(buffer[i]) << endl;
    }

    //const string response = "ACK\r\n";

    //writeData(reinterpret_cast<const uint8_t*>(response.data()), response.size());
}
