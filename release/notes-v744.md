适用于 Canon EOS R5 Mark II，佳能固件 1.3.2。

## V7.4.4 · RAW 短片码率与电子快门声

- **8K RAW 和 4K SRAW 新增 S1、S2、S3**。在「短片记录尺寸」第三页的主文件画质栏选择，目标码率约为 Light 的 2/3、1/2、1/3。同一采样模式内换档无需重启。
- **调整 8K OG Binned 码率**。以 29.97P 为例，Light 为 1050 Mbps，S1、S2、S3 依次为 700、525、350 Mbps。59.94P 和 50P 的 S3 为 566 Mbps。[查看完整码率表](https://github.com/UUhiteCat/R52-Setsuna/blob/V7.4.4/docs/0-功能介绍.md#raw-短片码率)
- **菜单与回放**。选择画质时可预览码率和剩余录制时间。新录 CRM 保存标称码率，详细回放页按每段短片显示档位和码率，支持识别旧片。
- **修复慢速电子快门声**。使用 1/8 秒等慢速快门时，按下快门即可播放自定义音效，曝光结束时不再插入原厂尾音。

## 下载与升级

- [Windows 安装助手](https://github.com/UUhiteCat/R52-Setsuna/releases/download/V7.4.4/CrazyLantern-R52-V7.4.4-Win64.exe) 适用于 Windows 10 / 11 x64。助手已内置完整卡包，使用助手安装只需下载这一个文件。
- [完整卡包](https://github.com/UUhiteCat/R52-Setsuna/releases/download/V7.4.4/R52_V7_4_4_FW132.zip) 供手动写卡使用。从 V7.4.3 升级时，成对替换根目录的两份 BIN，保留 `CFG/`、卡标记和机身 BOOT。若缺少 `CFG/RAWRATE.CFG`，从卡包补上即可。
- [SHA-256 校验清单](https://github.com/UUhiteCat/R52-Setsuna/releases/download/V7.4.4/SHA256SUMS.txt) 可核对安装助手与完整卡包。

[安装说明](https://github.com/UUhiteCat/R52-Setsuna/blob/V7.4.4/docs/2-该插件如何安装.md) · [版本更新日志](https://github.com/UUhiteCat/R52-Setsuna/blob/V7.4.4/CHANGELOG.md)
