load("//build/kernel/kleaf:kernel.bzl", "ddk_headers")
load("//build/kernel/oplus:oplus_modules_define.bzl", "define_oplus_ddk_module", "oplus_ddk_get_kernel_version", "oplus_ddk_get_target", "oplus_ddk_get_variant", "bazel_support_platform")
load("//build/kernel/oplus:oplus_modules_dist.bzl", "ddk_copy_to_dist_dir")

def version_compare(v1, v2):
    v1_parts = [int(x) for x in v1.split(".")]
    v2_parts = [int(x) for x in v2.split(".")]
    return v1_parts >= v2_parts

def define_oplus_local_modules():
    target = oplus_ddk_get_target()
    variant  = oplus_ddk_get_variant()
    kernel_build_variant = "{}_{}".format(target, variant)
    kernel_version = oplus_ddk_get_kernel_version()
    bazel_support_target = oplus_ddk_get_target()

    if bazel_support_target == "canoe" :
        oplusboot_ko_deps = [
            "//vendor/oplus/kernel/boot:oplusboot",
            "//vendor/oplus/kernel/boot:oplus_bsp_bootmode",
        ]
        oplus_bsp_boot_projectinfo_ko_deps = [
            "//vendor/oplus/kernel/boot:oplus_bsp_boot_projectinfo",
        ]
        panel_event_notifier_ko_deps = [
            "//soc-repo:{}/drivers/soc/qcom/panel_event_notifier".format(kernel_build_variant),
        ]
        tp_others_ko_deps = [
            "//vendor/oplus/kernel/device_info/device_info/bazel:device_info",
            "//vendor/oplus/kernel/touchpanel/touchpanel_notify/bazel:oplus_bsp_tp_notify",
            "//vendor/oplus/kernel/touchpanel/kernelFwUpdate/bazel:oplus_bsp_fw_update",
        ]
    else :
        oplusboot_ko_deps = []
        oplus_bsp_boot_projectinfo_ko_deps = []
        panel_event_notifier_ko_deps = []
        tp_others_ko_deps = []

    if bazel_support_platform == "qcom" :
        tp_custom_ko_deps = []
        tp_common_ko_deps = [
            "//vendor/oplus/kernel/touchpanel/oplus_touchscreen_v2:oplus_bsp_tp_custom",
        ]
        copts = []
    else :
        if version_compare(kernel_version, "6.12") :
            tp_custom_ko_deps = [
                "//kernel_device_modules-{}/drivers/soc/oplus/boot:oplus_bsp_boot_projectinfo".format(kernel_version),
            ]
            tp_common_ko_deps = [
                "//vendor/oplus/kernel/touchpanel/oplus_touchscreen_v2:oplus_bsp_tp_custom",
                "//kernel_device_modules-{}/drivers/gpu/drm/mediatek/mediatek_v2:mtk_disp_notify".format(kernel_version),
                "//kernel_device_modules-{}/drivers/gpu/drm/mediatek/mediatek_v2:mtk_panel_ext".format(kernel_version),
                "//kernel_device_modules-{}/drivers/soc/oplus/boot:oplus_bsp_boot_projectinfo".format(kernel_version),
                "//kernel_device_modules-{}/drivers/misc/mediatek/boot_common:mtk_boot_common".format(kernel_version),
                "//kernel_device_modules-{}/drivers/soc/oplus/boot:oplusboot".format(kernel_version),
                "//kernel_device_modules-{}/drivers/soc/oplus/device_info:device_info".format(kernel_version),
                "//kernel_device_modules-{}/drivers/base/kernelFwUpdate:oplus_bsp_fw_update".format(kernel_version),
                "//kernel_device_modules-{}/drivers/base/touchpanel_notify:oplus_bsp_tp_notify".format(kernel_version),
            ]
            copts = [
                "-I$(DEVICE_MODULES_PATH)/drivers/misc/mediatek/include/",
                "-I$(DEVICE_MODULES_PATH)/drivers/gpu/drm/mediatek/mediatek_v2/",
            ]
        else :
            tp_custom_ko_deps = []
            tp_common_ko_deps = [
                "//vendor/oplus/kernel/touchpanel/oplus_touchscreen_v2:oplus_bsp_tp_custom",
            ]
            copts = []

    define_oplus_ddk_module(
        name = "oplus_bsp_tp_syna_common",
        srcs = native.glob([
            "**/*.h",
            "Synaptics/synaptics_touch_panel_remote.c",
            "Synaptics/synaptics_common.c",
        ]),
        includes = ["."],
        copts = copts,
        ko_deps = [
            "//vendor/oplus/kernel/touchpanel/oplus_touchscreen_v2:oplus_bsp_tp_custom",
            "//vendor/oplus/kernel/touchpanel/oplus_touchscreen_v2:oplus_bsp_tp_common",
        ],
#        local_defines = ["CONFIG_REMOVE_OPLUS_FUNCTION"],
    )

    define_oplus_ddk_module(
        name = "oplus_bsp_tp_tcm_S3910",
        srcs = native.glob([
            "**/*.h",
            "Synaptics/Syna_tcm_S3910/synaptics_tcm_S3910.c",
            "Synaptics/Syna_tcm_S3910/synaptics_tcm_device_S3910.c",
        ]),
        ko_deps = [
            "//vendor/oplus/kernel/touchpanel/oplus_touchscreen_v2:oplus_bsp_tp_custom",
            "//vendor/oplus/kernel/touchpanel/oplus_touchscreen_v2:oplus_bsp_tp_common",
            "//vendor/oplus/kernel/touchpanel/oplus_touchscreen_v2:oplus_bsp_tp_syna_common",
        ],
        includes = ["."],
        copts = copts,
#        local_defines = ["CONFIG_REMOVE_OPLUS_FUNCTION"],
        conditional_defines = {
            "mtk":  ["CONFIG_TOUCHPANEL_MTK_PLATFORM","CONFIG_TOUCHPANEL_MULTI_NOFLASH"],
        },
    )

    define_oplus_ddk_module(
        name = "oplus_bsp_tp_tcm_oncell",
        srcs = native.glob([
            "**/*.h",
            "Synaptics/Syna_tcm_oncell/synaptics_tcm_oncell.c",
            "Synaptics/Syna_tcm_oncell/synaptics_tcm_device.c",
        ]),
        ko_deps = [
            "//vendor/oplus/kernel/touchpanel/oplus_touchscreen_v2:oplus_bsp_tp_custom",
            "//vendor/oplus/kernel/touchpanel/oplus_touchscreen_v2:oplus_bsp_tp_common",
            "//vendor/oplus/kernel/touchpanel/oplus_touchscreen_v2:oplus_bsp_tp_syna_common",
        ],
        includes = ["."],
        copts = copts,
#        local_defines = ["CONFIG_REMOVE_OPLUS_FUNCTION"],
        conditional_defines = {
            "mtk":  ["CONFIG_TOUCHPANEL_MTK_PLATFORM","CONFIG_TOUCHPANEL_MULTI_NOFLASH"],
        },
    )

    define_oplus_ddk_module(
        name = "oplus_bsp_tp_custom",
        srcs = native.glob([
            "**/*.h",
            "touch_custom/touch.c"
        ]),
        ko_deps = tp_custom_ko_deps + oplus_bsp_boot_projectinfo_ko_deps,
        includes = ["."],
        copts = copts,
        local_defines = ["CONFIG_OPLUS_FEATURE_OPROJECT"],
    )

    define_oplus_ddk_module(
        name = "oplus_bsp_tp_common",
        srcs = native.glob([
            "**/*.h",
            "util_interface/touch_interfaces.c",
            "touch_comon_api/touch_comon_api.c",
            "touchpanel_healthinfo/touchpanel_healthinfo.c",
            "touchpanel_healthinfo/touchpanel_exception.c",
            "touchpanel_autotest/touchpanel_autotest.c",
            "touchpanel_prevention/touchpanel_prevention.c",
            "touchpanel_common_driver.c",
            "touchpanel_proc.c",
            "tp_ioctl.c",
            "touchpanel_tui_support/touchpanel_tui_support.c",
            "message_list.c",
            "touch_pen/touch_pen_core.c",
            "touch_pen/touch_pen_algo.c",
        ]),
        ko_deps = tp_common_ko_deps + oplusboot_ko_deps + oplus_bsp_boot_projectinfo_ko_deps + panel_event_notifier_ko_deps + tp_others_ko_deps,
        includes = ["."],
        copts = copts,
        local_defines = ["CONFIG_TOUCHPANEL_NOTIFY", "CONFIG_TOUCHPANEL_OPLUS_MODULE"],
        conditional_defines = {
            "qcom":  ["CONFIG_QCOM_PANEL_EVENT_NOTIFIER"],
            "mtk":  ["CONFIG_OPLUS_MTK_DRM_GKI_NOTIFY", "CONFIG_TOUCHPANEL_MTK_PLATFORM"],
        },
    )

    ddk_headers(
        name = "config_headers",
        hdrs  = native.glob([
            "**/*.h",
        ]),
        includes = [".","touchpanel_notify"],
    )

    ddk_copy_to_dist_dir(
        name = "oplus_bsp_tp",
        module_list = [
            "oplus_bsp_tp_syna_common",
            "oplus_bsp_tp_tcm_S3910",
            "oplus_bsp_tp_tcm_oncell",
            "oplus_bsp_tp_custom",
            "oplus_bsp_tp_common",
        ],
    )
