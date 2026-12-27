![Yongwrt NSS for Xiaomi AX3600](https://www.getpicion.com/wp-content/uploads/2026/12/image-9.png)

# Yongwrt NSS for Xiaomi AX3600

**简体中文** | [繁體中文](README.zh-TW.md) | [English](README.en.md)

小米 AX3600(R3600,IPQ8071A)的 Yongwrt NSS 硬件加速版固件源码，246 MiB 大分区。基于 [JuliusBairaktaris/openwrt-ppe-nss](https://github.com/JuliusBairaktaris/openwrt-ppe-nss) 的 ppe-nss 分支(上游提交 `276a87d594`,OpenWrt 主线 + PPE/NSS 硬件转发)。上游说明见 [README-openwrt-ppe-nss.md](README-openwrt-ppe-nss.md)。

本仓库只有固件源码，不含 U-Boot。

**固件下载:<https://github.com/yongnetwork/yongwrt-xiaomi_ax3600/releases/latest>**

**刷机教程:<https://www.getpicion.com/archives/2887>**

## 刷之前先看

- 固件只能配合教程里的 Yongwrt U-Boot 和大分区表使用：先在原厂系统里用 SSH 刷 U-Boot,再在 U-Boot 网页刷分区表和固件。
- 这是 OpenWrt 主线开发版，不是正式版，长期稳定性还没验证。求稳请用官方 ImmortalWrt 25.12.2(同一个 U-Boot 也能刷)。
- **2026-12-27 版还没在 AX3600 真机上刷过**(和 12-22 版相比只换了软件源和两个软件包)。想用实测过的，请下载 [2026-12-22 版](https://github.com/yongnetwork/yongwrt-xiaomi_ax3600/releases/tag/nss-20261222)。
- 从官方版换到本固件，或者换回去，请在 U-Boot 网页刷，不要保留配置。
- 进 U-Boot 网页：拔电，按住 reset 插电，灯闪约 3 秒后松开，电脑设固定 IP 192.168.1.2,打开 http://192.168.1.1 。

## 硬件

| 项目 | 说明 |
| --- | --- |
| SoC | Qualcomm IPQ8071A,4 核 Cortex-A53 |
| 内存 / 闪存 | 512 MiB / 256 MiB NAND |
| 无线 | 5 GHz 4×4 Wi-Fi 6(最高 160 MHz)+ 2.4 GHz Wi-Fi 6,开源 ath11k 驱动;另有一颗 QCA9887(IoT 小天线,1×1 Wi-Fi 5,ath10k 驱动) |
| 网口 | 1 个千兆 WAN + 3 个千兆 LAN |

## 分区(246 MiB 大分区)

前 10 MiB(SBL、TZ、ART 校准等)保持原厂不动,U-Boot 分区换成 Yongwrt U-Boot。从 `0xa00000` 到闪存末尾的原厂双系统和 overlay 合并成一个 `rootfs`(246 MiB),整块是一个 UBI。刷入后可装插件的空间约 190 MiB。

## 改动

- **设备支持**:新增 `xiaomi_ax3600-stock` 机型(`ipq8071-ax3600-stock.dts`)。分区从 SMEM 读取，所以跟着闪存里的分区表走;根文件系统固定为 `ubiblock0_1`。
- **升级**:`platform.sh` 发现只有一个 `rootfs` 时总是写它，可以在系统里保留配置升级。原厂分区表下仍按小米双系统切换。
- **IoT 天线**:带上 QCA9887 的 ath10k-ct 驱动和固件，当第三个 5 GHz 用(默认关闭,149 信道)。参考仓库没带这颗芯片。
- **默认无线**:`files/etc/config/wireless` 预设三个频段(5G 160 MHz、2.4G、IoT),都默认关闭、没有密码。
- **默认设置**:`files/etc/uci-defaults/99-yongwrt` 把时区设成上海，用国内 NTP 服务器。主机名 Yongwrt。
- **U-Boot 环境变量、灯、网口、bootcount**:`xiaomi,ax3600-stock` 沿用 AX3600 的设置。
- **软件源**(2026-12-27 起):默认用 ImmortalWrt snapshots 的北京大学镜像，内置 ImmortalWrt 签名公钥，可以在线安装 PassWall、OpenClash、HomeProxy 等更多插件。`dnsmasq` 换成 `dnsmasq-full`,`ip-tiny` 换成 `ip-full`,否则其中一些装不上。不要"全部升级",只装需要的插件。内存只有 512 MB，不建议装 Docker。
- **内核模块源**:新增 `CONFIG_KMODS_REPO` 选项，镜像里的 kmods 源指向自建仓库，见下文。
- **feeds**:`feeds.conf.default` 锁定到当时编译用的提交(luci 和 nss-packages 用参考仓库作者的分支)。

## 实测

2026-12-21 到 12-22 在真机上刷入闪存实测：

- U-Boot 网页刷分区表和固件、启动、两路主无线发射、电脑到路由器有线 940 / 915 Mbit/s、在系统里保留配置升级，全部通过。
- NSS 已接管两路主无线和 IoT 无线;转发时 CPU 几乎空闲。
- 在线安装内核模块(`apk update`、模拟安装)正常。
- 2026-12-27 版：只在电脑上核对了镜像，并模拟安装了 200 个 LuCI 插件、协议和主题(188 个可以装)。同样的改动在 Linksys HomeWRK 真机上测试通过，**AX3600 真机还没测**。
- 还没测：长时间稳定性。

和官方 ImmortalWrt 25.12.2 对比(中国移动 300M/50M,WAN 接主路由，安卓 17 插电,speedtest.cn,单位 Mbps,下载 / 上传):

| 项目 | 本固件(NSS) | 官方 25.12.2 |
| --- | --- | --- |
| 电脑有线 | 377 / 40,CPU 0–2% | 379 / 40,CPU 10–16% |
| 手机 5G | 410 / 45,CPU 0–5% | 391 / 43(复测),CPU 11–26% |
| 手机 2.4G | 173 / 40 | 179 / 49(复测) |
| 手机 IoT 天线(5G 80 MHz) | 359 / 46 | 未测 |

300M 宽带下两者速度差不多，区别在 CPU 占用。2.4G 两边都因附近 WiFi 退回 20 MHz。

## 编译

需要 Linux 编译环境，依赖和 OpenWrt 官方要求相同。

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

产物在 `bin/targets/qualcommax/ipq807x/`:`*-xiaomi_ax3600-stock-squashfs-sysupgrade.bin`,在 U-Boot 网页刷入，或在系统里升级。

关于 `xiaomi_ax3600-nss.diffconfig`:

- 它开了 `CONFIG_ALL_KMODS`,会把全部内核模块都编出来，耗时很长。只想要固件镜像的话，删掉这一行。
- netatop、xtables-addons 编译不过，所以要加 `IGNORE_ERRORS=m` 跳过，不影响固件。
- `CONFIG_KMODS_REPO` 指向作者发布的内核模块源。只有内核 vermagic 完全一致的固件(`cd910537…`)才能装那里的模块。自己编的固件 vermagic 一般不同，请删掉这一行，或者改成你自己的源。发布脚本是 [scripts/publish-kmods.sh](scripts/publish-kmods.sh)。

## 默认设置

- 管理地址 `192.168.1.1`,用户 `root`,无密码
- 主机名 `Yongwrt`
- WiFi 默认关闭，先在后台设好密码再打开;5G 是 160 MHz,打开后约 1 分钟才有信号(要先做 DFS 检测)

## 致谢

PPE / NSS 硬件转发来自 [JuliusBairaktaris/openwrt-ppe-nss](https://github.com/JuliusBairaktaris/openwrt-ppe-nss) 和 [Qualcommax_NSS_Builder](https://github.com/JuliusBairaktaris/Qualcommax_NSS_Builder)。

## 许可

和 OpenWrt 一样，以 GPL-2.0 发布，见 [COPYING](COPYING)。
