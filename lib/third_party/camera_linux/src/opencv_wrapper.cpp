#include <iostream>
#include <opencv2/opencv.hpp>
#include <thread>
#include <atomic>

using namespace std;
using namespace cv;
    
std::thread videoThread;
std::atomic<bool> stopFlag(false);
Mat latestFrame;

// Extern C block to expose the function to C
extern "C" {
        // Function to capture video frames
        void runVideoCapture() {
            VideoCapture cap;
            int deviceID = 0;             // 0 = open default camera
            int apiID = cv::CAP_ANY;      // 0 = autodetect default API
            cap.open(deviceID, apiID);
            cap.set(cv::CAP_PROP_FRAME_WIDTH, 160);
            cap.set(cv::CAP_PROP_FRAME_HEIGHT, 120);
                if (!cap.isOpened()) {
                    cerr << "ERROR! Unable to open camera\n";
                    return ;
                }

                while (!stopFlag.load()) {
                    cap >> latestFrame;
                    if (latestFrame.empty()) {
                        break;
                    }

                }
                cap.release();
        }

        void startVideoCaptureInThread() {
            stopFlag = false;
            videoThread = std::thread(runVideoCapture);
            videoThread.detach();
        }

        void stopVideoCapture() {
             stopFlag = true;
            if (videoThread.joinable()) {
                videoThread.join();
            }
        }

        uint8_t* getLatestFrameBytes(int* length) {
            // Ensure the pointer is valid
            if (!length) {
                return nullptr;
            }
            *length = 0;  // Initialize length to 0
            if (latestFrame.empty()) {
                return nullptr;
            }
            vector<int> compression_params;
            compression_params.push_back(IMWRITE_JPEG_QUALITY);
            compression_params.push_back(50);
            // Encode the frame as JPEG
            vector<uint8_t> buf;
            bool encodeSuccess = imencode(".jpg", latestFrame, buf, compression_params );

            // Check if encoding was successful
            if (!encodeSuccess || buf.empty()) {
                return nullptr;
            }

            *length = static_cast<int>(buf.size());
                        cout << buf.size() << endl;
            // Allocate memory and copy data
            uint8_t* data = new uint8_t[(*length)];

            if (!data) {
                cout << "Memory allocation failed." << endl;
                return nullptr;
            }

            memcpy(data, buf.data(), *length);

            return data;
        }
}
 