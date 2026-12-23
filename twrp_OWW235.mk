#
# TWRP product config - OPPO Watch Sport (OWW235)
#

$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

$(call inherit-product, vendor/twrp/config/common.mk)
$(call inherit-product, device/oppo/OWW235/device.mk)

PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_SUPER_PARTITION := false

PRODUCT_DEVICE := OWW235
PRODUCT_NAME := twrp_OWW235
PRODUCT_BRAND := OPPO
PRODUCT_MODEL := OWW235
PRODUCT_MANUFACTURER := OPPO
PRODUCT_GMS_CLIENTID_BASE := android-oppo

# 运行时身份必须和真机一致，否则第三方 zip / 官方包的 updater assert 会拒装
PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="OWW235-user 11 RKQ1.220916.001.11_A.81.261009234121 01 release-keys" \
    PRODUCT_NAME=OWW235 \
    PRODUCT_DEVICE=OWW235 \
    PRODUCT_MODEL=OWW235 \
    PRODUCT_BRAND=OPPO \
    PRODUCT_MANUFACTURER=OPPO

BUILD_FINGERPRINT := OPPO/OWW235/OWW235:11/RKQ1.220916.001.11_A.81.261009234121/01:user/release-keys
