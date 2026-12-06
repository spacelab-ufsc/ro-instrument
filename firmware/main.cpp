//#include "drivers/gpio.hpp"
//#include "devices/esp.hpp"
#include "devices/gnss_pod.hpp"
#include <chrono>
#include <iostream>
#include <thread>
#include <string>

int main() {
    try {
        /*GPIO gpio(MAX_GPIO_EN_REG, 0);
        cout << "MAX GPIO register initialized\n";*/

        //ESP esp("/dev/ttyS3");
        GNSS_POD gnss_pod("/dev/ttyS3");
        
        bool run = true;
        while(run) {
            /*
            switch(opt) {
                case 1: {
                    cout << "Waiting for ESP data..." << endl;
                    string received_esp = esp.receiveData();
                    if (!received_esp.empty()) {
                        cout << "Received: " << received_esp << endl;
                        led.setValue(1);
                        this_thread::sleep_for(chrono::milliseconds(200));
                        led.setValue(0);
                        this_thread::sleep_for(chrono::milliseconds(200));
                    }
                    break;
                }

                case 2: {
                    string str = "Hello from BeagleV-Fire\r\n";
                    esp.sendData(str);
                    led.setValue(1);
                    this_thread::sleep_for(chrono::milliseconds(500));
                    led.setValue(0);
                    this_thread::sleep_for(chrono::milliseconds(500));
                    break;
                }
                
                default: {
                    cout << "Invalid option!";
                    break;
                }
            }*/

            
            string comando;
            cout << "Configuring GNSS receiver..." << endl;
            int opt;
            cout << "Type (1) to receive data or (2) to send command: " << endl;
            cin >> opt;
            cin.ignore();
            switch(opt) {
                case 1: {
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
                }
                default: {
                    cout << "Invalid option!" << endl;
                    break;
                }
            }
        }

        /*I2C i2c("/dev/i2c-1");
        ESP esp(i2c, 0x50);
        cout << "Payload initialized!" << endl;

        uint8_t mem_addr = 0x00;
        uint8_t data[8];

        esp.readData(mem_addr, data, sizeof(data));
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