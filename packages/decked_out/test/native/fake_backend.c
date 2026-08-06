#include <stdint.h>
#include <stdio.h>
#include <string.h>

#if defined(_WIN32)
#define DECKED_OUT_EXPORT __declspec(dllexport)
#else
#define DECKED_OUT_EXPORT __attribute__((visibility("default")))
#endif

static int initialized = 0;
static int action_set_active = 0;
static int overlay_active = 0;
static int text_entry_status = 0;
static char text_entry[64] = "";

DECKED_OUT_EXPORT int decked_out_initialize(void) {
  initialized = 1;
  return 0;
}

DECKED_OUT_EXPORT const char* decked_out_last_error(void) { return ""; }

DECKED_OUT_EXPORT void decked_out_shutdown(void) { initialized = 0; }

DECKED_OUT_EXPORT void decked_out_run_frame(void) {
  if (initialized) {
    overlay_active = 1;
    if (text_entry_status == 0 && text_entry[0] != '\0') {
      text_entry_status = 1;
    }
  }
}

DECKED_OUT_EXPORT int decked_out_controller_count(void) {
  return initialized ? 1 : 0;
}

DECKED_OUT_EXPORT uint64_t decked_out_controller_handle(int index) {
  return initialized && index == 0 ? 42 : 0;
}

DECKED_OUT_EXPORT int decked_out_controller_type(int index) {
  return initialized && index == 0 ? 1 : 0;
}

DECKED_OUT_EXPORT int decked_out_activate_action_set(
    uint64_t controller, const char* action_set) {
  action_set_active = controller == 42 && strcmp(action_set, "gameplay") == 0;
  return action_set_active;
}

DECKED_OUT_EXPORT int decked_out_digital(
    uint64_t controller, const char* action_set, const char* action) {
  return action_set_active && controller == 42 &&
         strcmp(action_set, "gameplay") == 0 && strcmp(action, "fire") == 0;
}

DECKED_OUT_EXPORT int decked_out_analog(
    uint64_t controller, const char* action_set, const char* action,
    float* x, float* y) {
  if (!action_set_active || controller != 42 ||
      strcmp(action_set, "gameplay") != 0 || strcmp(action, "move") != 0 ||
      x == NULL || y == NULL) {
    return 0;
  }
  *x = 0.25f;
  *y = -0.5f;
  return 1;
}

DECKED_OUT_EXPORT const char* decked_out_glyph(
    uint64_t controller, const char* action_set, const char* action,
    int digital) {
  if (controller == 42 && digital && strcmp(action_set, "gameplay") == 0 &&
      strcmp(action, "fire") == 0) {
    return "/tmp/steam-deck-a-button.png";
  }
  return "";
}

DECKED_OUT_EXPORT int decked_out_haptic(
    uint64_t controller, double intensity, int duration_ms) {
  return initialized && controller == 42 && intensity >= 0.0 &&
         intensity <= 1.0 && duration_ms >= 0;
}

DECKED_OUT_EXPORT int decked_out_show_text_entry(
    const char* description, const char* initial_text, int max_length,
    int secret) {
  (void)description;
  (void)initial_text;
  (void)secret;
  if (!initialized || max_length < 10) return 0;
  snprintf(text_entry, sizeof(text_entry), "%s", "Deck Pilot");
  text_entry_status = 0;
  return 1;
}

DECKED_OUT_EXPORT int decked_out_text_entry_status(void) {
  return text_entry_status;
}

DECKED_OUT_EXPORT int decked_out_text_entry_length(void) {
  return (int)strlen(text_entry);
}

DECKED_OUT_EXPORT int decked_out_copy_text_entry(char* output, int size) {
  const int required = decked_out_text_entry_length() + 1;
  if (output == NULL || size < required) return 0;
  memcpy(output, text_entry, (size_t)required);
  return 1;
}

DECKED_OUT_EXPORT int decked_out_overlay_active(void) {
  return overlay_active;
}
