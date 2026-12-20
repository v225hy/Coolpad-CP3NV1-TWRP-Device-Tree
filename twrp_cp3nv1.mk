#
# Copyright (C) 2026 The Android Open Source Project
# Copyright (C) 2026 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product-if-exists, $(SRC_TARGET_DIR)/product/gsi_keys.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)
$(call inherit-product-if-exists, vendor/twrp/config/common.mk)

# The product importer sets LOCAL_PATH to this makefile's actual directory.
$(call inherit-product, $(LOCAL_PATH)/device.mk)
$(call inherit-product-if-exists, $(LOCAL_PATH)/fox_cp3nv1.mk)

PRODUCT_DEVICE := cp3nv1
PRODUCT_NAME := twrp_cp3nv1
PRODUCT_BRAND := Coolpad
PRODUCT_MODEL := CP3NV1
PRODUCT_MANUFACTURER := coolpad
PRODUCT_RELEASE_NAME := cp3nv1

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="agn2262SG_CP25P_G1_UX12848_T_V07-user 13 CP25P.240201.1S.DGY 1706762671 release-keys"
BUILD_FINGERPRINT := Coolpad/CP3NV1/CP3NV1:13/CP25P.240201.1S.DGY/1706762671:user/release-keys
