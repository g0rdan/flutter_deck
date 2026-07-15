#include "include/flutter_deck/flutter_deck_ffi.h"

#include <gtest/gtest.h>

TEST(FlutterDeckFfi, StubReportsMissingSteamworks) {
#ifndef FLUTTER_DECK_WITH_STEAMWORKS
  EXPECT_NE(flutter_deck_initialize(), 0);
  EXPECT_NE(flutter_deck_last_error(), nullptr);
#endif
}

TEST(FlutterDeckFfi, InvalidControllerIndexIsSafe) {
  EXPECT_EQ(flutter_deck_controller_handle(-1), 0u);
}
