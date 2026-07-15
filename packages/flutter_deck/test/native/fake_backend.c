#include <stdint.h>
#include <stdio.h>
#include <string.h>

#if defined(_WIN32)
#define FLUTTER_DECK_EXPORT __declspec(dllexport)
#else
#define FLUTTER_DECK_EXPORT __attribute__((visibility("default")))
#endif

static int initialized = 0;
static int action_set_active = 0;
static int overlay_active = 0;
static int text_entry_status = 0;
static char text_entry[64] = "";

FLUTTER_DECK_EXPORT int flutter_deck_initialize(void) {
  initialized = 1;
  return 0;
}

FLUTTER_DECK_EXPORT const char* flutter_deck_last_error(void) { return ""; }

FLUTTER_DECK_EXPORT void flutter_deck_shutdown(void) { initialized = 0; }

FLUTTER_DECK_EXPORT void flutter_deck_run_frame(void) {
  if (initialized) {
    overlay_active = 1;
    if (text_entry_status == 0 && text_entry[0] != '\0') {
      text_entry_status = 1;
    }
  }
}

FLUTTER_DECK_EXPORT int flutter_deck_controller_count(void) {
  return initialized ? 1 : 0;
}

FLUTTER_DECK_EXPORT uint64_t flutter_deck_controller_handle(int index) {
  return initialized && index == 0 ? 42 : 0;
}

FLUTTER_DECK_EXPORT int flutter_deck_controller_type(int index) {
  return initialized && index == 0 ? 1 : 0;
}

FLUTTER_DECK_EXPORT int flutter_deck_activate_action_set(
    uint64_t controller, const char* action_set) {
  action_set_active = controller == 42 && strcmp(action_set, "gameplay") == 0;
  return action_set_active;
}

FLUTTER_DECK_EXPORT int flutter_deck_digital(
    uint64_t controller, const char* action_set, const char* action) {
  return action_set_active && controller == 42 &&
         strcmp(action_set, "gameplay") == 0 && strcmp(action, "fire") == 0;
}

FLUTTER_DECK_EXPORT int flutter_deck_analog(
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

FLUTTER_DECK_EXPORT const char* flutter_deck_glyph(
    uint64_t controller, const char* action_set, const char* action,
    int digital) {
  if (controller == 42 && digital && strcmp(action_set, "gameplay") == 0 &&
      strcmp(action, "fire") == 0) {
    return "/tmp/steam-deck-a-button.png";
  }
  return "";
}

FLUTTER_DECK_EXPORT int flutter_deck_haptic(
    uint64_t controller, double intensity, int duration_ms) {
  return initialized && controller == 42 && intensity >= 0.0 &&
         intensity <= 1.0 && duration_ms >= 0;
}

FLUTTER_DECK_EXPORT int flutter_deck_show_text_entry(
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

FLUTTER_DECK_EXPORT int flutter_deck_text_entry_status(void) {
  return text_entry_status;
}

FLUTTER_DECK_EXPORT int flutter_deck_text_entry_length(void) {
  return (int)strlen(text_entry);
}

FLUTTER_DECK_EXPORT int flutter_deck_copy_text_entry(char* output, int size) {
  const int required = flutter_deck_text_entry_length() + 1;
  if (output == NULL || size < required) return 0;
  memcpy(output, text_entry, (size_t)required);
  return 1;
}

FLUTTER_DECK_EXPORT int flutter_deck_overlay_active(void) {
  return overlay_active;
}
