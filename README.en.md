![Yongwrt NSS for Xiaomi AX3600](https://www.getpicion.com/wp-content/uploads/2026/12/image-9.png)

# Yongwrt NSS for Xiaomi AX3600

[简体中文](README.md) | [繁體中文](README.zh-TW.md) | **English**

Source of the Yongwrt NSS hardware-offload firmware for the Xiaomi AX3600 (R3600, IPQ8071A), with a 246 MiB big partition. It is based on the ppe-nss branch of [JuliusBairaktaris/openwrt-ppe-nss](https://github.com/JuliusBairaktaris/openwrt-ppe-nss) (upstream commit `276a87d594`: OpenWrt main plus PPE/NSS offload). The upstream README is kept as [README-openwrt-ppe-nss.md](README-openwrt-ppe-nss.md).

This repository holds the firmware source only. It does not include U-Boot.

**Downloads: <https://github.com/yongnetwork/yongwrt-xiaomi_ax3600/releases/latest>**

**Flashing guide (Chinese): <https://www.getpicion.com/archives/2887>**

## Before you flash

- The firmware only works with the Yongwrt U-Boot and big partition table from the guide: flash U-Boot over SSH from the stock system, then flash the partition table and the firmware in the U-Boot web page.
- This is an OpenWrt main development build, not a release. Long-term stability has not been tested. If you want a stable system, use the official ImmortalWrt 25.12.2, which the same U-Boot also accepts.
- When switching between the official firmware and this one, flash in the U-Boot web page and do not keep settings.
- To enter the U-Boot web page: unplug power, hold reset while plugging it back in, release after the LED blinks for about 3 seconds, set the PC to a static IP of 192.168.1.2 and open http://192.168.1.1 .

## Hardware

| Item | Details |
| --- | --- |
| SoC | Qualcomm IPQ8071A, 4× Cortex-A53 |
| RAM / flash | 512 MiB / 256 MiB NAND |
| Wireless | 5 GHz 4×4 Wi-Fi 6 (up to 160 MHz) + 2.4 GHz Wi-Fi 6, open-source ath11k driver; plus a QCA9887 (the IoT antenna, 1×1 Wi-Fi 5, ath10k driver) |
| Ethernet | 1 gigabit WAN + 3 gigabit LAN |

## Partitions (246 MiB big partition)

The first 10 MiB (SBL, TZ, ART calibration and so on) stay as shipped; only the U-Boot partition gets the Yongwrt U-Boot. Everything from `0xa00000` to the end of flash (the stock dual system and overlay) is merged into one `rootfs` of 246 MiB holding a single UBI. After flashing, about 190 MiB is free for packages.

## Changes

- **Device support**: new `xiaomi_ax3600-stock` device (`ipq8071-ax3600-stock.dts`). Partitions are read from SMEM, so the image follows whichever partition table is in flash; the root filesystem is always `ubiblock0_1`.
- **Upgrades**: `platform.sh` always writes `rootfs` when it is the only one, so in-system upgrades with settings kept work. With the stock partition table it still switches between Xiaomi's two systems.
- **IoT antenna**: the QCA9887 ath10k-ct driver and firmware are included, and the radio works as a third 5 GHz network (off by default, channel 149). The reference build leaves this chip out.
- **Default wireless**: `files/etc/config/wireless` presets all three radios (5G at 160 MHz, 2.4G, IoT), all off and without a password.
- **Defaults**: `files/etc/uci-defaults/99-yongwrt` sets the Asia/Shanghai time zone and Chinese NTP servers. Hostname is Yongwrt.
- **U-Boot environment, LEDs, ports, bootcount**: `xiaomi,ax3600-stock` reuses the AX3600 settings.
- **Package source** (since 2026-12-27): ImmortalWrt snapshots through the Peking University mirror, with the ImmortalWrt signing key included, so PassWall, OpenClash, HomeProxy and many more apps can be installed online. `dnsmasq-full` and `ip-full` replace the small versions, which some of these apps conflict with. Do not upgrade all packages at once. With 512 MB of RAM, Docker is not recommended. Outside China you can replace `https://mirrors.pku.edu.cn/immortalwrt` with `https://downloads.immortalwrt.org` in `/etc/apk/repositories.d/distfeeds.list`.
- **Kernel module feed**: a new `CONFIG_KMODS_REPO` option points the image's kmods feed at a self-hosted repository, see below.
- **Feeds**: `feeds.conf.default` is pinned to the commits used for the build (luci and nss-packages come from the reference author's branches).

## Testing

Flashed and tested on real hardware, 2026-12-21 to 12-22:

- Flashing the partition table and firmware in the U-Boot web page, booting, both main radios broadcasting, wired PC↔router 940 / 915 Mbit/s and in-system upgrade with settings kept all passed.
- NSS handles both main radios and the IoT radio; the CPU stays almost idle while forwarding.
- Installing kernel modules online (`apk update`, simulated install) works.
- The 2026-12-27 build was only checked on a PC: the image was inspected and installing 200 LuCI apps, protocols and themes was simulated (188 can be installed). The same change passed on a real Linksys HomeWRK, but **this build has not been flashed on an AX3600 yet**. The [2026-12-22 build](https://github.com/yongnetwork/yongwrt-xiaomi_ax3600/releases/tag/nss-20261222) is the tested one.
- Not yet tested: long-term stability.

Compared with official ImmortalWrt 25.12.2 (China Mobile 300M/50M, WAN behind the main router, Android 17 phone on charge, speedtest.cn, Mbps download / upload):

| Test | This firmware (NSS) | Official 25.12.2 |
| --- | --- | --- |
| PC, wired | 377 / 40, CPU 0–2% | 379 / 40, CPU 10–16% |
| Phone, 5G | 410 / 45, CPU 0–5% | 391 / 43 (retest), CPU 11–26% |
| Phone, 2.4G | 173 / 40 | 179 / 49 (retest) |
| Phone, IoT antenna (5G 80 MHz) | 359 / 46 | not tested |

On a 300M line both reach about the same speed; the difference is CPU load. 2.4G fell back to 20 MHz on both because of nearby Wi-Fi.

## Building

You need a Linux build host with the usual OpenWrt dependencies.

```sh
git clone https://github.com/yongnetwork/yongwrt-xiaomi_ax3600.git
cd yongwrt-xiaomi_ax3600
./scripts/feeds update -a
./scripts/feeds install -a
cp xiaomi_ax3600-nss.diffconfig .config
make defconfig
make download -j8
make -j$(nproc) IGNORE_ERRORS=m
```

The output is in `bin/targets/qualcommax/ipq807x/`: `*-xiaomi_ax3600-stock-squashfs-sysupgrade.bin`, for the U-Boot web page or an in-system upgrade.

About `xiaomi_ax3600-nss.diffconfig`:

- It sets `CONFIG_ALL_KMODS`, which builds every kernel module and takes a long time. Drop that line if you only want the image.
- netatop and xtables-addons fail to build, hence `IGNORE_ERRORS=m`; the image is not affected.
- `CONFIG_KMODS_REPO` points at the author's kernel module feed. Only an image with exactly the same kernel vermagic (`cd910537…`) can install modules from it. Your own build will usually differ, so remove the line or point it at your own feed. The publishing script is [scripts/publish-kmods.sh](scripts/publish-kmods.sh).

## Defaults

- Web/SSH at `192.168.1.1`, user `root`, no password
- Hostname `Yongwrt`
- Wi-Fi is off by default: set a password first, then turn it on. 5G uses 160 MHz and takes about a minute to come up after enabling (DFS check).

## Credits

PPE / NSS offload comes from [JuliusBairaktaris/openwrt-ppe-nss](https://github.com/JuliusBairaktaris/openwrt-ppe-nss) and [Qualcommax_NSS_Builder](https://github.com/JuliusBairaktaris/Qualcommax_NSS_Builder).

## License

GPL-2.0, like OpenWrt. See [COPYING](COPYING).
