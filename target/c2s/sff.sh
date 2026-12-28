# Copyright (c) 2025 Salvo Giangreco
# SPDX-License-Identifier: GPL-3.0-or-later

# SEC Floating Feature configuration file for Galaxy Note 20 Ultra (Exynos) (c2s)

# Enable AOD live clock
SEC_FLOATING_FEATURE_FRAMEWORK_CONFIG_AOD_ITEM=activeclock=7,aodversion=7,clocktransition,coverboldfont

# Rainbow LED Cover level
SEC_FLOATING_FEATURE_FRAMEWORK_CONFIG_NFC_LED_COVER_LEVEL=100

# Enable extra brightness feature
SEC_FLOATING_FEATURE_LCD_SUPPORT_EXTRA_BRIGHTNESS=TRUE

# SEC_FLOATING_FEATURE_CAMERA_CONFIG_VENDOR_LIB_INFO is not set here on purpose: ArtisanROM lists ArcSoft nodes that need
# its camera module, which is not ported yet (docs/c2s-port.md)

# The donor AirCommand only knows the "builtin" and "sticky" S Pen types: with the stock "canvas" it gets no BLE
# driver and crashes. The vendor copy of this file is patched in patches/spen_ble
SEC_FLOATING_FEATURE_COMMON_CONFIG_BLE_SPEN_SPEC=builtin,button,airmotion
