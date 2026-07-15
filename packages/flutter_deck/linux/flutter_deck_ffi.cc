#include "include/flutter_deck/flutter_deck_ffi.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <string>

#ifdef FLUTTER_DECK_WITH_STEAMWORKS
#include <steam/steam_api.h>
#endif

namespace {

std::string last_error;
std::string glyph_path;

#ifdef FLUTTER_DECK_WITH_STEAMWORKS
InputHandle_t controllers[STEAM_INPUT_MAX_COUNT] = {};
int controller_count = 0;

class TextInputState {
 public:
  int status = 0;
  std::string text;

  void Begin() {
    status = 0;
    text.clear();
  }

 private:
  STEAM_CALLBACK(TextInputState, OnDismissed, GamepadTextInputDismissed_t);
};

TextInputState text_input;

class OverlayState {
 public:
  bool active = false;

 private:
  STEAM_CALLBACK(OverlayState, OnActivated, GameOverlayActivated_t);
};

OverlayState overlay;

void OverlayState::OnActivated(GameOverlayActivated_t* event) {
  active = event->m_bActive != 0;
}

void TextInputState::OnDismissed(GamepadTextInputDismissed_t* event) {
  if (!event->m_bSubmitted) {
    status = -1;
    return;
  }
  const uint32 length = SteamUtils()->GetEnteredGamepadTextLength();
  std::string value(length + 1, '\0');
  if (!SteamUtils()->GetEnteredGamepadTextInput(value.data(), length + 1)) {
    status = -1;
    return;
  }
  value.resize(length);
  text = value;
  status = 1;
}

InputActionSetHandle_t SetHandle(const char* name) {
  return SteamInput()->GetActionSetHandle(name);
}
#else
int text_status = 0;
std::string text_value;
#endif

}  // namespace

int flutter_deck_initialize(void) {
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  char error_message[1024] = {};
  if (SteamAPI_InitFlat(error_message) != k_ESteamAPIInitResult_OK) {
    last_error = error_message;
    return 1;
  }
  if (!SteamInput()->Init(false)) {
    last_error = "Steam Input initialization failed";
    SteamAPI_Shutdown();
    return 2;
  }
  last_error.clear();
  return 0;
#else
  last_error =
      "flutter_deck was built without Steamworks; set STEAMWORKS_SDK and rebuild";
  return 1;
#endif
}

const char* flutter_deck_last_error(void) { return last_error.c_str(); }

void flutter_deck_shutdown(void) {
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  SteamInput()->Shutdown();
  SteamAPI_Shutdown();
#endif
}

void flutter_deck_run_frame(void) {
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  SteamAPI_RunCallbacks();
  SteamInput()->RunFrame(false);
  controller_count = SteamInput()->GetConnectedControllers(controllers);
#endif
}

int flutter_deck_controller_count(void) {
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  return controller_count;
#else
  return 0;
#endif
}

uint64_t flutter_deck_controller_handle(int index) {
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  return index >= 0 && index < controller_count ? controllers[index] : 0;
#else
  return 0;
#endif
}

int flutter_deck_controller_type(int index) {
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  if (index < 0 || index >= controller_count) return 0;
  switch (SteamInput()->GetInputTypeForHandle(controllers[index])) {
    case k_ESteamInputType_SteamDeckController:
      return 1;
    case k_ESteamInputType_SteamController:
      return 2;
    case k_ESteamInputType_XBox360Controller:
    case k_ESteamInputType_XBoxOneController:
    case k_ESteamInputType_GenericXInput:
      return 3;
    case k_ESteamInputType_PS3Controller:
    case k_ESteamInputType_PS4Controller:
    case k_ESteamInputType_PS5Controller:
      return 4;
    case k_ESteamInputType_SwitchJoyConPair:
    case k_ESteamInputType_SwitchJoyConSingle:
    case k_ESteamInputType_SwitchProController:
      return 5;
    default:
      return 6;
  }
#else
  return 0;
#endif
}

int flutter_deck_activate_action_set(uint64_t controller,
                                     const char* action_set) {
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  const auto handle = SetHandle(action_set);
  if (handle == 0) return 0;
  SteamInput()->ActivateActionSet(controller, handle);
  return 1;
#else
  return 0;
#endif
}

int flutter_deck_digital(uint64_t controller, const char* action_set,
                         const char* action) {
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  const auto handle = SteamInput()->GetDigitalActionHandle(action);
  if (handle == 0 || SetHandle(action_set) == 0) return -1;
  const auto data = SteamInput()->GetDigitalActionData(controller, handle);
  return data.bActive && data.bState ? 1 : 0;
#else
  return -1;
#endif
}

int flutter_deck_analog(uint64_t controller, const char* action_set,
                        const char* action, float* x, float* y) {
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  const auto handle = SteamInput()->GetAnalogActionHandle(action);
  if (handle == 0 || SetHandle(action_set) == 0 || x == nullptr || y == nullptr) {
    return 0;
  }
  const auto data = SteamInput()->GetAnalogActionData(controller, handle);
  if (!data.bActive) return 0;
  *x = std::clamp(data.x, -1.0f, 1.0f);
  *y = std::clamp(data.y, -1.0f, 1.0f);
  return 1;
#else
  return 0;
#endif
}

const char* flutter_deck_glyph(uint64_t controller, const char* action_set,
                               const char* action, int digital) {
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  EInputActionOrigin origins[STEAM_INPUT_MAX_ORIGINS] = {};
  int count = 0;
  const auto set_handle = SetHandle(action_set);
  if (digital) {
    count = SteamInput()->GetDigitalActionOrigins(
        controller, set_handle, SteamInput()->GetDigitalActionHandle(action),
        origins);
  } else {
    count = SteamInput()->GetAnalogActionOrigins(
        controller, set_handle, SteamInput()->GetAnalogActionHandle(action),
        origins);
  }
  if (count <= 0) return nullptr;
  const char* path = SteamInput()->GetGlyphPNGForActionOrigin(
      origins[0], k_ESteamInputGlyphSize_Medium, 0);
  glyph_path = path == nullptr ? "" : path;
  return glyph_path.empty() ? nullptr : glyph_path.c_str();
#else
  return nullptr;
#endif
}

int flutter_deck_haptic(uint64_t controller, double intensity,
                        int duration_ms) {
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  const double bounded = std::clamp(intensity, 0.0, 1.0);
  const uint16 speed = static_cast<uint16>(bounded * 65535.0);
  SteamInput()->TriggerVibrationExtended(
      controller, speed, speed, speed, speed);
  return duration_ms >= 0 ? 1 : 0;
#else
  return 0;
#endif
}

int flutter_deck_show_text_entry(const char* description,
                                 const char* initial_text, int max_length,
                                 int secret) {
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  text_input.Begin();
  return SteamUtils()->ShowGamepadTextInput(
             secret ? k_EGamepadTextInputModePassword
                    : k_EGamepadTextInputModeNormal,
             k_EGamepadTextInputLineModeSingleLine, description,
             static_cast<uint32>(std::max(1, max_length)), initial_text)
             ? 1
             : 0;
#else
  return 0;
#endif
}

int flutter_deck_text_entry_status(void) {
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  return text_input.status;
#else
  return text_status;
#endif
}

int flutter_deck_text_entry_length(void) {
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  return static_cast<int>(text_input.text.size());
#else
  return static_cast<int>(text_value.size());
#endif
}

int flutter_deck_copy_text_entry(char* output, int size) {
  if (output == nullptr || size <= 0) return 0;
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  const auto& value = text_input.text;
#else
  const auto& value = text_value;
#endif
  if (size <= static_cast<int>(value.size())) return 0;
  std::memcpy(output, value.c_str(), value.size() + 1);
  return 1;
}

int flutter_deck_overlay_active(void) {
#ifdef FLUTTER_DECK_WITH_STEAMWORKS
  return overlay.active ? 1 : 0;
#else
  return 0;
#endif
}
