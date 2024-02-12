#define MINIAUDIO_IMPLEMENTATION
#include "miniaudio.h"
#include <stdio.h>

 ma_device recording_device;
 ma_engine engine;
void initAudio() {
  ma_result result;
    result = ma_engine_init(NULL, &engine);
    if (result != MA_SUCCESS) {
        printf("Could not init engine\n");

    }
}

void playAudio(char * file) {
    ma_engine_play_sound(&engine, file, NULL);
}

void data_callback(ma_device* pDevice, void* pOutput, const void* pInput, ma_uint32 frameCount)
{
    ma_encoder* pEncoder = (ma_encoder*)pDevice->pUserData;
    MA_ASSERT(pEncoder != NULL);

    ma_encoder_write_pcm_frames(pEncoder, pInput, frameCount, NULL);

    (void)pOutput;
}

void startRecording() {
     ma_result result;
     ma_encoder_config encoderConfig;
     ma_encoder encoder;
     ma_device_config deviceConfig;

    encoderConfig = ma_encoder_config_init(ma_encoding_format_wav, ma_format_f32, 2, 44100);
    deviceConfig = ma_device_config_init(ma_device_type_capture);
    deviceConfig.capture.format   = encoder.config.format;
    deviceConfig.capture.channels = encoder.config.channels;
    deviceConfig.sampleRate       = encoder.config.sampleRate;
    deviceConfig.dataCallback     = data_callback;
    deviceConfig.pUserData        = &encoder;

    if (ma_encoder_init_file("test.wav", &encoderConfig, &encoder) != MA_SUCCESS) {
        printf("Failed to initialize output file.\n");
        return ;
    }

    result = ma_device_init(NULL, &deviceConfig, &recording_device);
    if (result != MA_SUCCESS) {
        printf("Failed to initialize capture device.\n");
        return ;
    }

    result = ma_device_start(&recording_device);
    if (result != MA_SUCCESS) {
        printf("Failed to start device.\n");
        return;
    }
}

void stopRecording() {
     ma_result result;
    result = ma_device_stop(&recording_device);
}

  