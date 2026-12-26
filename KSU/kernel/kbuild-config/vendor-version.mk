# SPDX-License-Identifier: GPL-2.0-only
#
# Metadata for the vendored SukiSU snapshot in this repository.
# Update this file together with the KSU/ tree. The numeric kernel-manager
# version and the full version string are derived from these values, so they
# only change when the KSU driver snapshot is updated.

# Latest upstream release tag at snapshot time (without the leading "v").
KSU_VENDOR_TAG := 3.0.1

# Short commit and branch of the upstream SukiSU builtin snapshot.
KSU_VENDOR_COMMIT := c776d8ab
KSU_VENDOR_BRANCH := builtin

# Upstream main commit count at snapshot time, used by the version formula:
# KSU_VERSION = VERSION_BASE + KSU_VENDOR_MAIN_COUNT + VERSION_OFFSET.
KSU_VENDOR_MAIN_COUNT := 4208
