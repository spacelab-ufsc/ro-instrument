#include "devices/gnss_pod.hpp"

GNSS_POD::GNSS_POD(const string& device) : uart(device){
}

void GNSS_POD::sendCommand(const string& command) {
    string comm = command + "\r\n";
    uart.writeData(reinterpret_cast<const uint8_t*>(comm.data()), comm.size());
}

string GNSS_POD::receiveData() {
    uint8_t buffer[256];
    size_t received = uart.readData(buffer, sizeof(buffer));
    if(received == 0) {
        return "";
    }
    return string(reinterpret_cast<const char*>(buffer), received);    
}