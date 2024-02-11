#ifndef FLUTTER_PLUGIN_MINIAUDIO_PLUGIN_H_
#define FLUTTER_PLUGIN_MINIAUDIO_PLUGIN_H_

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>

#include <memory>

namespace miniaudio {

class MiniaudioPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  MiniaudioPlugin();

  virtual ~MiniaudioPlugin();

  // Disallow copy and assign.
  MiniaudioPlugin(const MiniaudioPlugin&) = delete;
  MiniaudioPlugin& operator=(const MiniaudioPlugin&) = delete;

  // Called when a method is called on this plugin's channel from Dart.
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
};

}  // namespace miniaudio

#endif  // FLUTTER_PLUGIN_MINIAUDIO_PLUGIN_H_
