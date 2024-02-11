#include "include/miniaudio/miniaudio_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>

#include "miniaudio_plugin.h"

void MiniaudioPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  miniaudio::MiniaudioPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}
