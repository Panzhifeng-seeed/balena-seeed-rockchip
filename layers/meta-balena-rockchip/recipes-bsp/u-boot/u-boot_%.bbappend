FILESEXTRAPATHS:prepend := "${THISDIR}/files:${SEEED_ROCKCHIP_LAYERDIR}/recipes-bsp/u-boot/files:"

inherit resin-u-boot

# resin-u-boot supplies the generic resin config fragments; the rockchip v5
# defconfigs already carry everything board-specific (SPL memory layout,
# env geometry, hush, FAT, setexpr, nvme).
SRC_URI:append = " \
    file://0002-balena-bootcommand.patch \
    file://0005-balena-setexpr-decimal-result.patch \
"

# resin-u-boot adds generated env files during configure; remove stale copies
# first so repeated configure executions stay idempotent.  config_defaults.h
# only exists on the 2017.09 skeleton (v5 pulls config_resin.h via env_resin.h).
do_configure:prepend() {
    sed -i '/^#include <env_resin.h>$/d; /^[[:space:]]*BALENA_ENV$/d' \
        ${S}/include/env_default.h
    [ -f ${S}/include/config_defaults.h ] &&
        sed -i '/^#include <config_resin.h>$/d' ${S}/include/config_defaults.h || true
    sed -i '/^return;$/d' ${S}/common/console.c
    sed -i 's/os_bc_wr_sz=0xd /os_bc_wr_sz=0xc /' ${S}/include/env_resin.h
}

python __anonymous() {
    deps = d.getVarFlag('do_inject_check_crc32_cmd', 'deps') or []
    if isinstance(deps, str):
        deps = deps.split()
    if 'do_unpack' not in deps:
        deps.append('do_unpack')
    d.setVarFlag('do_inject_check_crc32_cmd', 'deps', deps)
}

do_inject_check_crc32_cmd() {
    if ${@bb.utils.contains('OS_OVERLAP_CHECK_ENABLED', '1', 'true', 'false', d)}; then
        if ! grep -q -r "cmd_tbl_t" ${S}/cmd/; then
            sed -i 's/cmd_tbl_t/struct cmd_tbl/g' ${UNPACKDIR}/balena_check_crc32.c
        fi
        if [ ! -f ${S}/include/env.h ]; then
            sed -i 's/env.h/common.h/g' ${UNPACKDIR}/balena_check_crc32.c
            if ! grep -q env_get "${S}/include/common.h"; then
                sed -i 's/env_get/getenv/g' ${UNPACKDIR}/balena_check_crc32.c
                sed -i 's/env_set/setenv/g' ${UNPACKDIR}/balena_check_crc32.c
            fi
        fi
        cp ${UNPACKDIR}/balena_check_crc32.c ${S}/cmd/
        if ! grep -q "balena_check_crc32" ${S}/cmd/Makefile; then
            cat >> ${S}/cmd/Makefile << EOF2
ifndef CONFIG_SPL_BUILD
obj-y += balena_check_crc32.o
endif
EOF2
        fi
    fi
}

BALENA_UBOOT_DEVICES = "0 1"
UBOOT_EXTLINUX = "1"
UBOOT_EXTLINUX_LABELS = "balenaOS"
UBOOT_EXTLINUX_ROOT = "${resin_kernel_root}"
UBOOT_EXTLINUX_KERNEL_ARGS = "${os_cmdline}"
# FDTOVERLAYS is fully env-driven: the GPU overlay is the factory default,
# seeded into the deployed extra_uEnv.txt below and toggled via dt-overlays;
# FDT/FDTOVERLAYS are macro-expanded by the BSP 0013-pxe patch.
GPU_FDTOVERLAY = "../rockchip-rk3588-panthor-gpu.dtbo"
GPU_FDTOVERLAY:recomputer-rk3576-devkit = "../rockchip-rk3576-panfrost-gpu.dtbo"
UBOOT_EXTLINUX_FDTOVERLAYS = "${fdtoverlays}"
BALENA_UBOOT_DEVICES = "0 1"
BALENA_UBOOT_DEVICE_TYPES = "mmc nvme"
BALENA_BOOT_PART = "3"
BALENA_DEFAULT_ROOT_PART = "4"
BALENA_UBOOT_DEVICE_TYPES = "mmc nvme"

do_deploy:append() {
    KERNEL_CMDLINE_ARGS_FLASHER="console=tty1 console=ttyFIQ0,1500000n8 rw root=LABEL=flash-rootA rootfstype=ext4 rootwait flasher"

    install -d ${DEPLOY_DIR_IMAGE}/extlinux
    cat > ${DEPLOY_DIR_IMAGE}/extlinux/extlinux.conf_flasher <<EOF2
default balenaOS

LABEL balenaOS
    KERNEL /${KERNEL_IMAGETYPE}
    FDT /\${board_dtb}
    FDTOVERLAYS \${fdtoverlays}
    APPEND ${KERNEL_CMDLINE_ARGS_FLASHER}
EOF2
}

do_deploy:append:rk3588() {
    printf 'fdtoverlays=%s\n' "${GPU_FDTOVERLAY}" > ${DEPLOYDIR}/extra_uEnv.txt
    cat > ${DEPLOY_DIR_IMAGE}/extlinux/extlinux.conf <<EOF2
default balenaOS

LABEL balenaOS
    KERNEL /${KERNEL_IMAGETYPE}
    FDT /\${board_dtb}
    FDTOVERLAYS \${fdtoverlays}
    APPEND \${resin_kernel_root} \${os_cmdline} console=ttyFIQ0,1500000n8 rootfstype=ext4 rootwait initcall_blacklist=rockchip_sfc_driver_init,vendor_storage_init
EOF2
}

do_deploy:append:rk3576() {
    printf 'fdtoverlays=%s\n' "${GPU_FDTOVERLAY}" > ${DEPLOYDIR}/extra_uEnv.txt
    cat > ${DEPLOY_DIR_IMAGE}/extlinux/extlinux.conf <<EOF2
default balenaOS

LABEL balenaOS
    KERNEL /${KERNEL_IMAGETYPE}
    FDT /\${board_dtb}
    FDTOVERLAYS \${fdtoverlays}
    APPEND \${resin_kernel_root} \${os_cmdline} console=ttyFIQ0,1500000n8 rootfstype=ext4 rootwait
EOF2
}
