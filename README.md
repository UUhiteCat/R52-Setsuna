![CrazyLantern 大开眼界 旗舰新生｜EOS R5 Mark II 的 4K60 FINE、Open Gate RAW、DGO 照片RAW 双 ISO 融合与智能连拍](docs/images/crazylantern-overview.png)

# R52 CrazyLantern V7.4.3

> **Windows 安装助手测试版 · ForceMark 1**　[下载测试版 EXE](https://raw.githubusercontent.com/UUhiteCat/R52-Setsuna/installer-beta/beta/CrazyLantern-R52-V7.4.3-ForceMark1-Win64.exe) · [测试说明](beta/README.md) · [SHA-256](beta/SHA256SUMS.txt)
>
> 请选择已备份的存储卡进行测试。下方 Release 链接提供正式版。

CrazyLantern 是一款免费的存储卡插件，适用于 **Canon EOS R5 Mark II，佳能固件 1.3.2**。插件从存储卡启动，相机保留原厂固件。

**[版本更新日志](CHANGELOG.md)** · [下载最新版](https://github.com/UUhiteCat/R52-Setsuna/releases/latest) · [功能介绍](docs/0-功能介绍.md)

## 两种安装方式

准备 Windows 电脑、exFAT 存储卡和 USB 读卡器，就可以独立制作启动卡。只有查询或更改机身 BOOT 时才需要连接相机。自行构建卡包时还需准备佳能固件文件。

### 1. 下载源码，自己构建卡包

1. [下载源码](https://github.com/UUhiteCat/R52-Setsuna/archive/refs/heads/main.zip)并解压，按[构建说明](docs/1-如何构建该固件插件.md)准备工具，指定 FIR 所在的文件夹。
2. 新卡将 `R52_V7_4_3_FW132.zip` 解压到根目录。已有配置的卡按下方迁移说明处理。按[脚本安装步骤](docs/2-该插件如何安装.md#用脚本安装)，用 `card_boot.py` 设置卡启动标记，然后安全弹出卡。
3. 让相机无卡开机，通过 USB 连接电脑。用 `probe.py` 查询机身启动设置，按需用 `bootdisk.py` 开启 **BOOT**。

### 2. 从 Release 下载安装助手和现成卡包

在 [V7.4.3 发布页](https://github.com/UUhiteCat/R52-Setsuna/releases/tag/V7.4.3) 可以直接下载以下文件。

| 下载 | 用途 |
|---|---|
| [Windows 安装助手](https://github.com/UUhiteCat/R52-Setsuna/releases/download/V7.4.3/CrazyLantern-R52-V7.4.3-Win64.exe) | 适用于 Windows 10 / 11 64 位，已内置完整卡包。只用助手安装时，下载这一个文件即可。 |
| [V7.4.3 完整卡包](https://github.com/UUhiteCat/R52-Setsuna/releases/download/V7.4.3/R52_V7_4_3_FW132.zip) | 供手动写卡使用，解压后把里面的文件和文件夹放到卡根目录。 |
| [SHA-256 校验清单](https://github.com/UUhiteCat/R52-Setsuna/releases/download/V7.4.3/SHA256SUMS.txt) | 核对安装助手和完整卡包的文件摘要。 |

1. 将卡插入读卡器，打开助手，点击「我知道了，继续」进入「存储卡」。按提示以管理员身份继续。
2. 刷新列表，选择并检查目标卡。依次点击「写入完整卡包」和「设置卡标记」，然后安全弹出卡。机身已开启 BOOT 时，制卡到这里就完成了。
3. 如需设置机身，让相机无卡开机并通过 USB 连接电脑。进入「机身 BOOT」，点击「读取机身版本」，确认型号和版本匹配后查询并按需开启 BOOT。详见[图形安装步骤](docs/2-该插件如何安装.md#用安装助手安装)。

**机身 BOOT 是让相机从卡启动的持久设置。** 开启后，等 USB 服务结束，断线并正常关机，插入准备好的启动卡再开机。双卡使用时只需一张启动卡。

## 启动卡目录

如果已有使用 CFG 目录的启动卡，保留 `CFG/`、卡标记和机身 BOOT，替换根目录两份 BIN。要使用内置音效，将卡包 `CFG/SOUND/` 中需要的 WAV 复制到启动卡同名目录，保留自己的文件和选择记录。安装助手会优先保留已有 WAV，按剩余名额补充内置音效。

插件在卡根目录只占用 `AUTOEXEC.BIN`、`S1_AUTOEXEC.BIN` 和 `CFG/` 文件夹。配置在 `CFG/R52SW0.CFG` 和 `CFG/R52SW1.CFG`，照片 LUT、DGO 标定和快门音分别在 `CFG/PHOTO_LUT/`、`CFG/DGO_CFG/`、`CFG/SOUND/`。双卡时整套放在启动卡上。[目录全图和迁移方法](docs/2-该插件如何安装.md#一放入-bin-和配套-cfg)

## 当前功能

- **机身菜单语言**。支持简体中文、繁體中文和英文，其他机身语言使用英文。RAW 短片规格和确认项保留英文。
- **[DGO 照片RAW（双 ISO 融合）](docs/0-功能介绍.md#照片-dgo)**。一次曝光，以两种 ISO 读出并融合为一张 CR3，保留更多高光细节。可选择普通无损 RAW 或 C-RAW，支持全幅和 1.6× 裁切。可用机械快门或电子前帘单拍，连拍仅支持 L 和 H，H 档最高约 6 张/秒。内置参考标定，如需[校正黑电平](docs/4-DGO黑电平矫正.md)，用常用镜头按[64 张暗场清单](docs/dgo/DGO-64-Checklist.png)拍完，选择一个目录即可一次计算三份文件。[28 档 ISO 实测与高光、暗部分配图](docs/0-功能介绍.md#动态范围对比)
- **照片 LUT**。在取景和 JPEG 中应用 CUBE，支持 Q 速控选择、每个 LUT 独立的曝光与色彩参数、卡上导入和删除。Library 最多放 32 个 CUBE，同时可导入 16 个。
- **OG RAW**。提供 8K RAW 和 4K SRAW 的 3:2 Full、Binned 模式。录制 59.94P 或 50P 时请选择 Binned 或 17:9，8K RAW 还需使用轻量级画质。
- **4K60 FINE 超采样**。支持 59.94P（NTSC）和 50P（PAL）。在兼容的 4K DCI 或 UHD 模式下选择 FINE 即可。
- **智能连拍缓存管理**。实时显示缓存容量条，在缓存将满时自动进入慢速连拍。支持自定义缓存清理时的连拍速度和恢复全速连拍的缓存余量，以适配不同存储卡。
- **[电子快门声](docs/0-功能介绍.md#自定义电子快门音)**。内置 7 段音效，可直接试听、选择和恢复原厂声。`CFG/SOUND/` 支持最多 8 个 WAV。
- **变形镜头监看**。在取景和图库中使用 1.25× 至 2.00× 的反挤压倍率。
- **双卡资源定位**。支持 SD 启动、CFexpress 记录。

[功能介绍](docs/0-功能介绍.md) · [构建](docs/1-如何构建该固件插件.md) · [安装](docs/2-该插件如何安装.md) · [卸载](docs/3-该插件如何卸载.md)

## 达芬奇 CRM 修复

如果 8K Open Gate 素材在 DaVinci Resolve 的 Full 解码下出现底部条带或花屏，可在安装助手的 **更多 → 达芬奇 CRM 修复** 中检测本机 SDK。选择 CPU + CUDA，或包含 OpenCL 的扩展方案。助手会保留原件备份，也可以还原原版。操作前请保存工程并退出达芬奇。

只适用于已核对的 Windows 版 `CrmSdk.dll 2.10.0.22`。修改会使原数字签名失效，内存和显存占用可能增加。无需连接相机或读卡器。[使用说明和独立脚本](docs/5-达芬奇CRM修复.md)

## 快速救砖

如果相机无法开机、开机后黑屏或显示 **ERR70**，请按以下步骤恢复。

1. 将电源开关拨至 **OFF**，取出机身内的所有存储卡，包括 CFexpress 卡和 SD 卡。
2. 取出电池，等待 **至少 10 秒** 后再装回。保持两个卡槽为空，打开电源，确认相机恢复正常。
3. 如需停用 CrazyLantern，请按[卸载说明](docs/3-该插件如何卸载.md)移除插件。如需继续使用，请按[安装说明](docs/2-该插件如何安装.md)将插件重新写入启动卡。

## 开发者

- [@vibecoder114](https://github.com/vibecoder114)
- [@WinHGGG](https://github.com/WinHGGG)
- [@UUhiteCat](https://github.com/UUhiteCat)
