#
# OPPO Watch X2 (OWW251) device config
#
# recovery/root/** 由 TARGET_RECOVERY_DEVICE_DIRS 自动拷进 recovery ramdisk：
#   recovery/root/system/etc/{recovery,twrp}.fstab   mount / fastbootd 用
#   recovery/root/init.recovery.qcom*.rc             建 /dev/block 链接、UDC 名兜底
#   recovery/root/system/bin/rebootedl.sh            EDL 兜底脚本
#   recovery/root/system/bin/install-twrp.sh         覆盖官方 recovery
#

LOCAL_PATH := device/oppo/OWW251

# TWRP 认设备名用，避免刷入时提示不匹配
PRODUCT_PROPERTY_OVERRIDES += \
    ro.twrp.target.devices=OWW251

# ---------------------------------------------------------------------------
# crypto blobs（从本机 /vendor、/system 提取，32 位）
# 关键：keymaster@4.1-service-qti 硬依赖 android.hardware.keymaster@3.0.so，
# 缺这个会 CANNOT LINK，解密永远失败。必须把 system/lib 下的几个 keymaster
# /gatekeeper /libion 一起拷进 recovery ramdisk。
#
# 2026-12-17 夜（分支 crypto-4.1）：重新打开解密，blob 全部恢复。
# 唯一例外是 prebuilt/system/lib/android.hardware.keymaster@3.0.so —— 它由 build
# 系统自己装进 recovery root（run #77 就是撞在这个 target 上报
# "overriding commands for target .../system/lib/android.hardware.keymaster@3.0.so"），
# 再 COPY_FILES 一次会直接把编译打挂，所以那一行保持注释。
# 4.0/4.1/gatekeeper/libion 几个 .so 不冲突，照拷（vendor HAL 在 recovery 里
# 找不到 /system/lib 就起不来）。
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/prebuilt/vendor/etc/vintf/manifest.xml:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/etc/vintf/manifest.xml

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/prebuilt/vendor/bin/qseecomd:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/bin/qseecomd \
    $(LOCAL_PATH)/prebuilt/vendor/bin/hw/android.hardware.keymaster@4.1-service-qti:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/bin/hw/android.hardware.keymaster@4.1-service-qti \
    $(LOCAL_PATH)/prebuilt/vendor/bin/hw/android.hardware.gatekeeper@1.0-service-qti:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/bin/hw/android.hardware.gatekeeper@1.0-service-qti \
    $(LOCAL_PATH)/prebuilt/vendor/bin/hw/vendor.qti.hardware.qseecom@1.0-service:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/bin/hw/vendor.qti.hardware.qseecom@1.0-service \
    $(LOCAL_PATH)/prebuilt/vendor/lib/libQSEEComAPI.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib/libQSEEComAPI.so \
    $(LOCAL_PATH)/prebuilt/vendor/lib/libqtikeymaster4.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib/libqtikeymaster4.so \
    $(LOCAL_PATH)/prebuilt/vendor/lib/libkeymasterutils.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib/libkeymasterutils.so \
    $(LOCAL_PATH)/prebuilt/vendor/lib/libkeymasterdeviceutils.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib/libkeymasterdeviceutils.so \
    $(LOCAL_PATH)/prebuilt/vendor/lib/libkeymasterprovision.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib/libkeymasterprovision.so \
    $(LOCAL_PATH)/prebuilt/vendor/lib/libqcbor.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib/libqcbor.so \
    $(LOCAL_PATH)/prebuilt/vendor/lib/libdrmfs.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib/libdrmfs.so \
    $(LOCAL_PATH)/prebuilt/vendor/lib/libQBTA_handler.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib/libQBTA_handler.so \
    $(LOCAL_PATH)/prebuilt/vendor/lib/vendor.qti.hardware.qseecom@1.0.so:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/lib/vendor.qti.hardware.qseecom@1.0.so \
    $(LOCAL_PATH)/prebuilt/vendor/etc/init/qseecomd.rc:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/etc/init/qseecomd.rc \
    $(LOCAL_PATH)/prebuilt/vendor/etc/init/android.hardware.keymaster@4.1-service-qti.rc:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/etc/init/android.hardware.keymaster@4.1-service-qti.rc \
    $(LOCAL_PATH)/prebuilt/vendor/etc/init/android.hardware.gatekeeper@1.0-service-qti.rc:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/etc/init/android.hardware.gatekeeper@1.0-service-qti.rc \
    $(LOCAL_PATH)/prebuilt/vendor/etc/init/vendor.qti.hardware.qseecom@1.0-service.rc:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/etc/init/vendor.qti.hardware.qseecom@1.0-service.rc \
    $(LOCAL_PATH)/prebuilt/system/lib/android.hardware.keymaster@4.0.so:$(TARGET_COPY_OUT_RECOVERY)/root/system/lib/android.hardware.keymaster@4.0.so \
    $(LOCAL_PATH)/prebuilt/system/lib/android.hardware.keymaster@4.1.so:$(TARGET_COPY_OUT_RECOVERY)/root/system/lib/android.hardware.keymaster@4.1.so \
    $(LOCAL_PATH)/prebuilt/system/lib/android.hardware.gatekeeper@1.0.so:$(TARGET_COPY_OUT_RECOVERY)/root/system/lib/android.hardware.gatekeeper@1.0.so \
    $(LOCAL_PATH)/prebuilt/system/lib/libion.so:$(TARGET_COPY_OUT_RECOVERY)/root/system/lib/libion.so
