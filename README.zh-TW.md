![Yongwrt NSS for Xiaomi AX3600](https://www.getpicion.com/wp-content/uploads/2026/12/image-9.png)

# Yongwrt NSS for Xiaomi AX3600

[简体中文](README.md) | **繁體中文** | [English](README.en.md)

小米 AX3600(R3600,IPQ8071A)的 Yongwrt NSS 硬體加速版韌體原始碼,246 MiB 大分割區。基於 [JuliusBairaktaris/openwrt-ppe-nss](https://github.com/JuliusBairaktaris/openwrt-ppe-nss) 的 ppe-nss 分支(上游提交 `276a87d594`,OpenWrt 主線 + PPE/NSS 硬體轉發)。上游說明見 [README-openwrt-ppe-nss.md](README-openwrt-ppe-nss.md)。

本倉庫只有韌體原始碼，不含 U-Boot。

**韌體下載:<https://github.com/yongnetwork/yongwrt-xiaomi_ax3600/releases/latest>**

**刷機教學:<https://www.getpicion.com/archives/2887>**

## 刷之前先看

- 韌體只能搭配教學裡的 Yongwrt U-Boot 和大分割區表使用：先在原廠系統裡用 SSH 刷 U-Boot,再在 U-Boot 網頁刷分割區表和韌體。
- 這是 OpenWrt 主線開發版，不是正式版，長期穩定性還沒驗證。求穩請用官方 ImmortalWrt 25.12.2(同一個 U-Boot 也能刷)。
- 從官方版換到本韌體，或者換回去，請在 U-Boot 網頁刷，不要保留設定。
- 進 U-Boot 網頁：拔電，按住 reset 插電，燈閃約 3 秒後放開，電腦設固定 IP 192.168.1.2,打開 http://192.168.1.1 。

## 硬體

| 項目 | 說明 |
| --- | --- |
| SoC | Qualcomm IPQ8071A,4 核 Cortex-A53 |
| 記憶體 / 快閃記憶體 | 512 MiB / 256 MiB NAND |
| 無線 | 5 GHz 4×4 Wi-Fi 6(最高 160 MHz)+ 2.4 GHz Wi-Fi 6,開源 ath11k 驅動;另有一顆 QCA9887(IoT 小天線,1×1 Wi-Fi 5,ath10k 驅動) |
| 網口 | 1 個 Gigabit WAN + 3 個 Gigabit LAN |

## 分割區(246 MiB 大分割區)

前 10 MiB(SBL、TZ、ART 校準等)保持原廠不動,U-Boot 分割區換成 Yongwrt U-Boot。從 `0xa00000` 到快閃記憶體末尾的原廠雙系統和 overlay 合併成一個 `rootfs`(246 MiB),整塊是一個 UBI。刷入後可裝套件的空間約 190 MiB。

## 改動

- **裝置支援**:新增 `xiaomi_ax3600-stock` 機型(`ipq8071-ax3600-stock.dts`)。分割區從 SMEM 讀取，所以跟著快閃記憶體裡的分割區表走;根檔案系統固定為 `ubiblock0_1`。
- **升級**:`platform.sh` 發現只有一個 `rootfs` 時總是寫它，可以在系統裡保留設定升級。原廠分割區表下仍按小米雙系統切換。
- **IoT 天線**:帶上 QCA9887 的 ath10k-ct 驅動和韌體，當第三個 5 GHz 用(預設關閉,149 頻道)。參考倉庫沒帶這顆晶片。
- **預設無線**:`files/etc/config/wireless` 預設三個頻段(5G 160 MHz、2.4G、IoT),都預設關閉、沒有密碼。
- **預設設定**:`files/etc/uci-defaults/99-yongwrt` 把時區設成上海，用中國的 NTP 伺服器。主機名 Yongwrt。
- **U-Boot 環境變數、燈、網口、bootcount**:`xiaomi,ax3600-stock` 沿用 AX3600 的設定。
- **套件來源**(2026-12-27 起):預設用 ImmortalWrt snapshots 的北京大學鏡像，內建 ImmortalWrt 簽章公鑰，可以線上安裝 PassWall、OpenClash、HomeProxy 等更多外掛。`dnsmasq` 換成 `dnsmasq-full`,`ip-tiny` 換成 `ip-full`,否則其中一些裝不上。不要「全部升級」,只裝需要的外掛。記憶體只有 512 MB，不建議裝 Docker。
- **核心模組來源**:新增 `CONFIG_KMODS_REPO` 選項，映像裡的 kmods 來源指向自建倉庫，見下文。
- **feeds**:`feeds.conf.default` 鎖定到當時編譯用的提交(luci 和 nss-packages 用參考倉庫作者的分支)。

## 實測

2026-12-21 到 12-22 在真機上刷入快閃記憶體實測：

- U-Boot 網頁刷分割區表和韌體、開機、兩路主無線發射、電腦到路由器有線 940 / 915 Mbit/s、在系統裡保留設定升級，全部通過。
- NSS 已接管兩路主無線和 IoT 無線;轉發時 CPU 幾乎閒置。
- 線上安裝核心模組(`apk update`、模擬安裝)正常。
- 2026-12-27 版：只在電腦上核對了映像，並模擬安裝了 200 個 LuCI 外掛、協定和主題(188 個可以裝)。同樣的改動在 Linksys HomeWRK 實機上測試通過，**AX3600 實機還沒測**。實測過的是 [2026-12-22 版](https://github.com/yongnetwork/yongwrt-xiaomi_ax3600/releases/tag/nss-20261222)。
- 還沒測：長時間穩定性。

和官方 ImmortalWrt 25.12.2 對比(中國移動 300M/50M,WAN 接主路由，安卓 17 插電,speedtest.cn,單位 Mbps,下載 / 上傳):

| 項目 | 本韌體(NSS) | 官方 25.12.2 |
| --- | --- | --- |
| 電腦有線 | 377 / 40,CPU 0–2% | 379 / 40,CPU 10–16% |
| 手機 5G | 410 / 45,CPU 0–5% | 391 / 43(複測),CPU 11–26% |
| 手機 2.4G | 173 / 40 | 179 / 49(複測) |
| 手機 IoT 天線(5G 80 MHz) | 359 / 46 | 未測 |

300M 寬頻下兩者速度差不多，區別在 CPU 佔用。2.4G 兩邊都因附近 WiFi 退回 20 MHz。

## 編譯

需要 Linux 編譯環境，相依套件和 OpenWrt 官方要求相同。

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

產物在 `bin/targets/qualcommax/ipq807x/`:`*-xiaomi_ax3600-stock-squashfs-sysupgrade.bin`,在 U-Boot 網頁刷入，或在系統裡升級。

關於 `xiaomi_ax3600-nss.diffconfig`:

- 它開了 `CONFIG_ALL_KMODS`,會把全部核心模組都編出來，耗時很長。只想要韌體映像的話，刪掉這一行。
- netatop、xtables-addons 編譯不過，所以要加 `IGNORE_ERRORS=m` 跳過，不影響韌體。
- `CONFIG_KMODS_REPO` 指向作者發布的核心模組來源。只有核心 vermagic 完全一致的韌體(`cd910537…`)才能裝那裡的模組。自己編的韌體 vermagic 一般不同，請刪掉這一行，或者改成你自己的來源。發布腳本是 [scripts/publish-kmods.sh](scripts/publish-kmods.sh)。

## 預設設定

- 管理位址 `192.168.1.1`,使用者 `root`,無密碼
- 主機名 `Yongwrt`
- WiFi 預設關閉，先在後台設好密碼再打開;5G 是 160 MHz,打開後約 1 分鐘才有訊號(要先做 DFS 偵測)

## 致謝

PPE / NSS 硬體轉發來自 [JuliusBairaktaris/openwrt-ppe-nss](https://github.com/JuliusBairaktaris/openwrt-ppe-nss) 和 [Qualcommax_NSS_Builder](https://github.com/JuliusBairaktaris/Qualcommax_NSS_Builder)。

## 授權

和 OpenWrt 一樣，以 GPL-2.0 發布，見 [COPYING](COPYING)。
