#!/system/bin/sh
# OWW251 /data 解密自检脚本 —— 在 TWRP 终端里直接跑：twrp-crypto-check.sh
# 输出同时写一份到 /tmp/crypto-check.log，方便 adb pull 出来。

OUT=/tmp/crypto-check.log
: > "$OUT"

say() { echo "$*" | tee -a "$OUT"; }
sec() { echo "" | tee -a "$OUT"; echo "===== $* =====" | tee -a "$OUT"; }

sec "crypto 属性"
for p in ro.crypto.state ro.crypto.type ro.crypto.dm_default_key.options_format.version \
         ro.crypto.set_dun ro.crypto.fs_crypto_blkdev twrp.decrypt.done \
         twrp.mount_to_decrypt sys.usb.controller; do
    say "$p = $(getprop $p)"
done

sec "加密布局判定"
if [ -e /metadata/vold/metadata_encryption/keymaster_key_blob ]; then
    say "metadata key blob 存在 -> FBE + metadata 加密（dm-default-key）"
    ls -l /metadata/vold/metadata_encryption/ | tee -a "$OUT"
else
    say "没有 /metadata/vold/metadata_encryption/keymaster_key_blob -> 不是 metadata 加密"
fi
if [ -e /data/unencrypted/key/version ]; then
    say "有 /data/unencrypted/key/version -> 纯 FBE（按用户凭据解）"
    cat /data/unencrypted/key/version | tee -a "$OUT"
fi
if [ -e /data/system/users/gatekeeper.password.key ]; then
    say "有 gatekeeper.password.key -> 用户 0 用密码/PIN"
fi
if [ -e /data/system/users/gatekeeper.pattern.key ]; then
    say "有 gatekeeper.pattern.key -> 用户 0 用图案"
fi

sec "fstab 里的 /data 条目（TWRP 实际读到的）"
grep -n "/data" /etc/twrp.fstab 2>/dev/null | tee -a "$OUT"
grep -n "/data" /etc/recovery.fstab 2>/dev/null | tee -a "$OUT"
say "-> twrp.fstab 必须有 keydirectory=，否则 Is_FBE=false，会退到 FDE 死路"
say "-> recovery.fstab 必须有 metadata_encryption=，否则 MetadataCrypt 直接失败"

sec "dm 设备"
ls -l /dev/block/mapper 2>/dev/null | tee -a "$OUT"
ls -l /dev/block/dm-* 2>/dev/null | tee -a "$OUT"

sec "keymaster / gatekeeper / weaver 依赖"
ls -l /system/lib/android.hardware.keymaster* /system/lib/android.hardware.gatekeeper* \
      /system/lib/android.hardware.weaver* 2>/dev/null | tee -a "$OUT"
for bin in /vendor/bin/hw/android.hardware.keymaster@4.1-service-qti \
           /vendor/bin/hw/android.hardware.gatekeeper@1.0-service-qti \
           /vendor/bin/qseecomd; do
    [ -e "$bin" ] || { say "缺 $bin"; continue; }
    say "--- ldd $bin"
    ldd "$bin" 2>&1 | grep -i "not found" | tee -a "$OUT"
done
say "（上面每出现一行 not found，就是解密失败的根因，把对应 .so 补进 prebuilt/ 即可）"

sec "keystore"
ls -l /system/bin/keystore 2>/dev/null | tee -a "$OUT"
say "init.svc.keystore = $(getprop init.svc.keystore)"
ls -l /system/lib/libkeystore_binder.so /system/lib/libkeystore_aidl.so 2>/dev/null | tee -a "$OUT"

sec "关键服务状态"
for s in vendor.qseecomd qseecom-service vendor.keymaster-4-1 gatekeeper-1-0 keystore adbd; do
    say "init.svc.$s = $(getprop init.svc.$s)"
done

sec "recovery.log 里的解密关键行"
grep -nE "Key_Directory|Is_FBE|metadata|decrypt|keystore|CANNOT LINK|Starting TWRP|footer" \
     /tmp/recovery.log 2>/dev/null | tail -40 | tee -a "$OUT"

sec "GUI 初始化次数（= 黑屏次数，>1 说明恢复程序在重启）"
say "Starting TWRP 出现 $(grep -c 'Starting TWRP' /tmp/recovery.log 2>/dev/null) 次"
say "framebuffer: 出现 $(grep -c 'framebuffer:' /tmp/recovery.log 2>/dev/null) 次"

echo "" | tee -a "$OUT"
echo "已写入 $OUT" | tee -a "$OUT"
