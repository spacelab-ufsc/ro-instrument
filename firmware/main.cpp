#include "drivers/gpio.hpp"
//#include "devices/gnss_pod.hpp"
#include <chrono>
#include <iostream>
#include <thread>
#include <string>

int main() {
    try {
        GPIO gnss(GNSS_BASE_ADDRESS, GNSS_REGION_SIZE);
        
        //GNSS_POD gnss_pod("/dev/ttyS3");
        
        bool run = true;
        while(run) {
            string comando;
            cout << "Configuring GNSS receiver..." << endl;
            int opt;
            cout << "Type (1) to receive GNSS_POD data, (2) to send GNSS_POD command or (3) to test GNSS acquisition: " << endl;
            cin >> opt;
            cin.ignore();
            switch(opt) {
                /*case 1: {
                    cout << "Waiting for GNSS data..." << endl;
                    string received_gnss_pod = gnss_pod.receiveData();
                    if (!received_gnss_pod.empty()) {
                        cout << "Received: " << received_gnss_pod << endl;
                    }
                    break;
                }
                case 2: {
                    cout << "Type a command or 'exit' to quit: " << endl;
                    getline(cin, comando);
                    if (comando == "exit") {
                        run = false;
                        break;
                    }
                    if (comando.empty()) {
                        continue;
                    }
                    gnss_pod.sendCommand(comando);
                    cout << "Command sent: " << comando << endl;
                    break;
                }*/
                case 3:
                    uint32_t id = gnss.read(0x10);
                    cout << "GNSS perpheral ID: 0x" << hex << uppercase << id << endl;
                    gnss.write(0x04, 25);
                    gnss.write(0x08, 12);
                    gnss.write(0x00, 1);
                    uint32_t enable = gnss.read(0x00);
                    uint32_t doppler = gnss.read(0x04);
                    uint32_t sat_id = gnss.read(0x08);
                    cout << dec;
                    cout << "Enable: " << enable << endl;
                    cout << "Doppler frequency: " << doppler << endl;
                    cout << "Satellite ID: " << sat_id << endl;
                default: {
                    cout << "Invalid option!" << endl;
                    break;
                }
            }
        }

        /*I2C i2c("/dev/i2c-1");
        OBDH obdh(i2c, 0x50);
        cout << "Payload initialized!" << endl;

        uint8_t mem_addr = 0x00;
        uint8_t data[8];

        obdh.readData(mem_addr, data, sizeof(data));
        cout << "Received data" << endl;

        for(uint8_t byte : data) {
            cout << hex << static_cast<int>(byte) << endl;
        }*/
    }

    catch (const exception& error) {
        cerr << "Error: " << error.what() << endl;
        return 1;
    }

    return 0;
}
