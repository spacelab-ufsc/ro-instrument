#ifndef GNSS_POD_HPP
#define GNSS_POD_HPP

#include "drivers/uart.hpp"

using namespace std;

class GNSS_POD {
    private:
        UART uart;
    public:
        explicit GNSS_POD(const string& device);
        void sendCommand(const string& command);
        string receiveData();
};

#endif