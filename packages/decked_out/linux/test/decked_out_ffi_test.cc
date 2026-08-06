#include "include/decked_out/decked_out_ffi.h"

#include <gtest/gtest.h>

TEST(DeckedOutFfi, StubReportsMissingSteamworks) {
#ifndef DECKED_OUT_WITH_STEAMWORKS
  EXPECT_NE(decked_out_initialize(), 0);
  EXPECT_NE(decked_out_last_error(), nullptr);
#endif
}

TEST(DeckedOutFfi, InvalidControllerIndexIsSafe) {
  EXPECT_EQ(decked_out_controller_handle(-1), 0u);
}
