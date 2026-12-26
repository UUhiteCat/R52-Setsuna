适用于 Canon EOS R5 Mark II，机身固件 1.3.2。

## 新增功能

- **机身菜单支持繁體中文**。插件菜单和 Q 速控会跟随机身切换简体中文、繁體中文或英文。其他语言显示英文。

## 修复

- **DGO RAW**。增加了专用的图片配置文件，修复了亮度渲染异常的问题。支持的普通无损 RAW 还会写入佳能 DPP 显影配方。
- **UHD 59.94P FINE 录制**。修正部分 Canon Log 配置从低分辨率待机开始录制时的帧率判断，解决使用「自动 1」切换到取景器后，取景器和后屏同时黑屏、直到停录才恢复的问题。
- **OG Binned 启动**。修复开启对焦呼吸校正时，部分镜头在切换到 8K OG Binned 并自动重启后可能持续黑屏的问题。
- **取景器画幅**。修复 RAW 预设为 OG Full 或 OG Binned 时，开机后从普通 4K 切到 FINE，取景器仍可能按 3:2 显示的问题。

## 下载

- [Windows 安装助手](https://github.com/UUhiteCat/R52-Setsuna/releases/download/V7.4.0/CrazyLantern-R52-V7.4.0-Win64.exe) 已内置完整卡包，使用助手安装只需下载这一个文件。
- [完整卡包](https://github.com/UUhiteCat/R52-Setsuna/releases/download/V7.4.0/R52_V7_4_0_FW132.zip) 供手动安装使用。已有 V7.3.1 启动卡可替换根目录的两份 BIN，保留原有 `CFG/` 文件夹。
