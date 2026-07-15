#ifndef FLUTTER_DECK_FFI_H_
#define FLUTTER_DECK_FFI_H_

#include <stdint.h>

#if defined(__GNUC__)
#define FLUTTER_DECK_EXPORT __attribute__((visibility("default")))
#else
#define FLUTTER_DECK_EXPORT
#endif

#ifdef __cplusplus
extern "C" {
#endif

FLUTTER_DECK_EXPORT int flutter_deck_initialize(void);
FLUTTER_DECK_EXPORT const char* flutter_deck_last_error(void);
FLUTTER_DECK_EXPORT void flutter_deck_shutdown(void);
FLUTTER_DECK_EXPORT void flutter_deck_run_frame(void);
FLUTTER_DECK_EXPORT int flutter_deck_controller_count(void);
FLUTTER_DECK_EXPORT uint64_t flutter_deck_controller_handle(int index);
FLUTTER_DECK_EXPORT int flutter_deck_controller_type(int index);
FLUTTER_DECK_EXPORT int flutter_deck_activate_action_set(
    uint64_t controller, const char* action_set);
FLUTTER_DECK_EXPORT int flutter_deck_digital(
    uint64_t controller, const char* action_set, const char* action);
FLUTTER_DECK_EXPORT int flutter_deck_analog(
    uint64_t controller, const char* action_set, const char* action,
    float* x, float* y);
FLUTTER_DECK_EXPORT const char* flutter_deck_glyph(
    uint64_t controller, const char* action_set, const char* action,
    int digital);
FLUTTER_DECK_EXPORT int flutter_deck_haptic(
    uint64_t controller, double intensity, int duration_ms);
FLUTTER_DECK_EXPORT int flutter_deck_show_text_entry(
    const char* description, const char* initial_text, int max_length,
    int secret);
FLUTTER_DECK_EXPORT int flutter_deck_text_entry_status(void);
FLUTTER_DECK_EXPORT int flutter_deck_text_entry_length(void);
FLUTTER_DECK_EXPORT int flutter_deck_copy_text_entry(char* output, int size);
FLUTTER_DECK_EXPORT int flutter_deck_overlay_active(void);

#ifdef __cplusplus
}
#endif

#endif  // FLUTTER_DECK_FFI_H_
