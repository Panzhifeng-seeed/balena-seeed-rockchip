include balena-image.inc

IMAGE_INSTALL:append = " \
    u-boot-extlinux \
    board-access-keys \
    dt-overlays \
"

# image_types_balena names BALENA_DOCKER_IMG after the DATETIME-versioned
# ${IMAGE_NAME}, so the file only exists when do_image_docker ran in the
# *current* build.  A bootloader-only change reruns do_image_balenaos_img
# (it depends on virtual/bootloader:do_deploy) with a fresh DATETIME while
# do_image_docker stays cached, and do_image_size_check then fails with
# FileNotFoundError.  Regenerate the docker image every build (~1 min) so
# the versioned names stay in lockstep.
do_image_docker[nostamp] = "1"

# do_resin_boot_dirgen_and_deploy only runs after do_rootfs upstream, but the
# boot partition files it copies come from the deploy directory; without an
# explicit deploy dependency a deploy-only change ships stale boot files.
do_resin_boot_dirgen_and_deploy[depends] += "virtual/kernel:do_deploy virtual/bootloader:do_deploy"

BALENA_BOOT_PARTITION_FILES:append:recomputer-rk3588-devkit = " \
    idbloader.img:/ \
    u-boot.itb:/ \
    ${KERNEL_IMAGETYPE}${KERNEL_INITRAMFS}-${MACHINE}.bin:/${KERNEL_IMAGETYPE} \
    rk3588-recomputer-rk3588-devkit-recomputer-rk3588-devkit.dtb:/rk3588-recomputer-rk3588-devkit.dtb \
    rockchip-rk3588-panthor-gpu-recomputer-rk3588-devkit.dtbo:/rockchip-rk3588-panthor-gpu.dtbo \
    rk3588-i2c3-m1-recomputer-rk3588-devkit.dtbo:/rk3588-i2c3-m1.dtbo \
    rk3588-pwm0-m1-recomputer-rk3588-devkit.dtbo:/rk3588-pwm0-m1.dtbo \
    rk3588-pwm1-m1-recomputer-rk3588-devkit.dtbo:/rk3588-pwm1-m1.dtbo \
    rk3588-pwm14-m2-recomputer-rk3588-devkit.dtbo:/rk3588-pwm14-m2.dtbo \
    rk3588-pwm15-m3-recomputer-rk3588-devkit.dtbo:/rk3588-pwm15-m3.dtbo \
    rk3588-uart4-m0-recomputer-rk3588-devkit.dtbo:/rk3588-uart4-m0.dtbo \
    recomputer-rk3588-devkit-cam0-rpi-v2-recomputer-rk3588-devkit.dtbo:/recomputer-rk3588-devkit-cam0-rpi-v2.dtbo \
    recomputer-rk3588-devkit-cam0-rpi-v3-recomputer-rk3588-devkit.dtbo:/recomputer-rk3588-devkit-cam0-rpi-v3.dtbo \
    recomputer-rk3588-devkit-cam1-rpi-v2-recomputer-rk3588-devkit.dtbo:/recomputer-rk3588-devkit-cam1-rpi-v2.dtbo \
    recomputer-rk3588-devkit-cam1-rpi-v3-recomputer-rk3588-devkit.dtbo:/recomputer-rk3588-devkit-cam1-rpi-v3.dtbo \
    recomputer-rk3588-devkit-halow-wifi-recomputer-rk3588-devkit.dtbo:/recomputer-rk3588-devkit-halow-wifi.dtbo \
    recomputer-rk3588-devkit-raspi-7inch-touchscreen-recomputer-rk3588-devkit.dtbo:/recomputer-rk3588-devkit-raspi-7inch-touchscreen.dtbo \
    extlinux/extlinux.conf:/extlinux/extlinux.conf \
"

# Same boot-partition bundle for the RK3576: raw loaders, the initramfs
# bundle kernel, the board DTB, all shipped overlays (U-Boot loads them
# from this FAT partition) and the runtime extlinux (bare kernels
# cannot resolve root=UUID= without an initramfs).
BALENA_BOOT_PARTITION_FILES:append:recomputer-rk3576-devkit = " \
    idbloader.img:/ \
    u-boot.itb:/ \
    ${KERNEL_IMAGETYPE}${KERNEL_INITRAMFS}-${MACHINE}.bin:/${KERNEL_IMAGETYPE} \
    rk3576-recomputer-rk3576-devkit-recomputer-rk3576-devkit.dtb:/rk3576-recomputer-rk3576-devkit.dtb \
    rockchip-rk3576-panfrost-gpu-recomputer-rk3576-devkit.dtbo:/rockchip-rk3576-panfrost-gpu.dtbo \
    rk3576-can0-m2-recomputer-rk3576-devkit.dtbo:/rk3576-can0-m2.dtbo \
    rk3576-can1-m3-recomputer-rk3576-devkit.dtbo:/rk3576-can1-m3.dtbo \
    rk3576-i2c3-m0-recomputer-rk3576-devkit.dtbo:/rk3576-i2c3-m0.dtbo \
    rk3576-pwm2-ch6-m0-recomputer-rk3576-devkit.dtbo:/rk3576-pwm2-ch6-m0.dtbo \
    rk3576-uart3-m1-recomputer-rk3576-devkit.dtbo:/rk3576-uart3-m1.dtbo \
    recomputer-rk3576-devkit-cam0-rpi-v2-recomputer-rk3576-devkit.dtbo:/recomputer-rk3576-devkit-cam0-rpi-v2.dtbo \
    recomputer-rk3576-devkit-cam0-rpi-v3-recomputer-rk3576-devkit.dtbo:/recomputer-rk3576-devkit-cam0-rpi-v3.dtbo \
    recomputer-rk3576-devkit-cam1-rpi-v2-recomputer-rk3576-devkit.dtbo:/recomputer-rk3576-devkit-cam1-rpi-v2.dtbo \
    recomputer-rk3576-devkit-cam1-rpi-v3-recomputer-rk3576-devkit.dtbo:/recomputer-rk3576-devkit-cam1-rpi-v3.dtbo \
    recomputer-rk3576-devkit-dp-4k-recomputer-rk3576-devkit.dtbo:/recomputer-rk3576-devkit-dp-4k.dtbo \
    recomputer-rk3576-devkit-halow-wifi-recomputer-rk3576-devkit.dtbo:/recomputer-rk3576-devkit-halow-wifi.dtbo \
    recomputer-rk3576-devkit-raspi-7inch-touchscreen-recomputer-rk3576-devkit.dtbo:/recomputer-rk3576-devkit-raspi-7inch-touchscreen.dtbo \
    recomputer-rk3576-devkit-uart5-recomputer-rk3576-devkit.dtbo:/recomputer-rk3576-devkit-uart5.dtbo \
    extlinux/extlinux.conf:/extlinux/extlinux.conf \
"
