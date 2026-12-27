# CrazyLantern R52 Windows 安装助手

用户说明见[使用说明](使用说明.txt)。程序面向 Windows 10 / 11 x64，界面使用 .NET Framework 4.8 WPF，文件操作与机身操作由内置的 x64 CPython 3.12 独立进程执行。存储卡模式使用 Windows PowerShell 和系统存储管理模块。

每次打开助手时，先显示免费使用提醒和[仓库地址](https://github.com/UUhiteCat/R52-Setsuna)。可点击链接或复制地址，点击“我知道了，继续”进入「存储卡」。以管理员身份重新打开时也会显示提醒。

左侧「快速入门」提供「功能简介」和「使用说明」。前者介绍照片、短片、双卡和菜单功能，后者说明安装、移除及适用范围。两页都可以离线查看。

「存储卡」可独立完成读卡器检查、卡包安装与移除、卡标记设置及清除。提升权限和操作卡片时都无需相机。连接相机、读取版本、查询及更改启动设置都在「机身 BOOT」页完成。

### 排查卡标记操作失败

将安装助手复制到电脑后运行，关闭正在浏览存储卡的文件夹窗口、照片导入和同步程序。即使已取得管理员权限，其他程序打开的文件仍可能阻止助手独占访问存储卡。

设置卡标记时，助手优先请求独占访问。遇到短暂占用会在同一卷句柄上自动重试，最多尝试 6 次，累计等待 4.2 秒，另计 Windows 响应时间。重试后会再次核对分区。写入、刷盘和回读失败不会自动重试。

如果只有锁卷失败，错误窗口可能显示「强制设置」。请先把卡上的重要数据另存到电脑，停止文件传输并关闭访问该卡的程序。点击「强制设置」，核对目标卡并阅读警告。勾选风险确认后，点击「确认强制设置」。取消或关闭任一窗口都会停止本次操作。

确认仅对这一次设置生效。助手重新核对卡身份并尝试锁卷。若仍无法锁定，助手会将原始启动区备份到电脑，核对备份后再无锁写入，并在每次写入前后检查主、备启动区。**无锁写入期间若其他程序同时修改存储卡，仍可能损坏文件系统或丢失数据。启动区备份不含照片和视频。** 清除和恢复标记仍需成功锁卷。

出错后先点「检查存储卡」，核对主、备启动区状态。如果提示标记不完整或校验异常，请暂时不要把这张卡装入相机，也不要反复设置标记或格式化。保留电脑上 `%LOCALAPPDATA%\CrazyLantern\R52\CardBackups` 中这张卡的原始启动区备份。

存储卡操作遇到系统错误时，助手会说明失败步骤、系统错误码和本次写入进度。反馈时点「复制诊断信息」，只发送复制的文字即可。复制内容不包含卷标、设备序列号和电脑文件路径，无需发送备份文件或整份操作记录。

在「更多」中选择「关于软件」，可切换简体中文和英文、查看 Python 运行库许可、访问项目仓库和三位开发者的 GitHub 主页。语言偏好仅保存在电脑的 `%LOCALAPPDATA%\CrazyLantern\R52\language.txt`，与机身菜单语言相互独立。相机插件菜单和 Q 速控跟随机身语言显示简体中文、繁体中文或英文。其他语言使用英文，RAW 短片规格保留英文。

助手会把主题开关和音乐暂停状态保存在同一目录的 `theme.txt`。正常重开或以管理员身份重启都会延续主题。自动恢复时仍需确认免费提醒，随后才开始播放音乐。上次已暂停则保持暂停。点击「恢复默认」可关闭主题并记住这一选择。

## DGO RAW 显影

全幅 SDR 拍摄支持普通无损 RAW、C-RAW、RAW + JPEG 和 C-RAW + JPEG。新版改善了自动白平衡和 DPP 缩略图显示。需要提亮时，CR3 会嵌入基于 Camera Standard 的 Adobe 显影信息和佳能 DPP 配方，曝光或亮度滑块仍从 0 开始。

## DGO 黑电平矫正

在「更多」选择「DGO 黑电平矫正」。可保存中英文手机清单。64 张原始 CR3 一次导入，按画幅、光圈、ISO、曝光时间和遮光区读数自动分组。[拍摄与计算](../../docs/4-DGO黑电平矫正.md)在电脑上进行。安装助手内含 NumPy 和 rawpy，无需单独安装。39 个卡包文件含 CFG/DGO_CFG 的五份默认文件，开关初始为关闭。标定时请勿重新安装卡包。

## 电子快门声

完整卡包带有七份 WAV。安装时优先保留已有的声音和选择记录，按文件名顺序补至最多八个 WAV。普通移除保留选择记录，清除配置时同时移除有效的 R52SND 记录。用户自定义或改动过的 WAV 保留。详见[操作与格式](../../docs/0-功能介绍.md#自定义电子快门音)。

## 打包

在发布仓库根目录使用完整安装的 Windows x64 Python 3.12 运行。需要 Windows 自带的 .NET Framework 4.x 编译器与 WPF 程序集。先将 V7.4.3 的完整卡包放在电脑上。下列测试和打包均使用 `dist/V7.4.3/R52_V7_4_3_FW132.zip`。

```powershell
python -m pip install -r tools/dgo/requirements.txt
python -B -X utf8 tools/installer/build_windows.py --package dist/V7.4.3/R52_V7_4_3_FW132.zip --out dist/Windows-R52
```

打包器核对卡包摘要、内容和目录清单，打入已发布的完整卡包、BootDisk 与卡标记工具、Python 运行环境。运行时解压到独立临时目录，退出时清理。界面使用的音频和图像由编译器直接嵌入助手，不会写入存储卡。

助手用 Windows WPD 的只读设备属性获取机型和固件版本，兼容 `Canon EOS R5m2`、`3-1.3.2` 这类机身返回值。首次识别不启动相机的厂商服务。机身 BOOT 操作前会重新读取并比对同一台设备。安装助手无需固件更新文件，自行构建卡包所需的输入见[构建说明](../../docs/1-如何构建该固件插件.md)。

「更多 → 达芬奇 CRM 修复」使用 [resolve_crm.py](../resolve_crm.py) 操作本机匹配的 CRM 解码组件。进入页面只检查文件，用户确认后才会替换并核对。安装器不附带目标 DLL。[适用范围与恢复](../../docs/5-达芬奇CRM修复.md)

## 离线检查

在电脑上运行以下命令，无需相机、读卡器、真实存储卡或管理员权限。每次发布都要保留存储卡的详细报错功能。`--offline-check` 会将内置后端模拟的锁定失败传给弹窗，核对版本、接口、错误码与脱敏复制结果。`--card-diagnostics-check` 另行检查中英文、两套主题和小窗口的显示，使用模拟剪贴板。

```powershell
python -B -X utf8 -m unittest discover -s tools/installer -p "test_*.py" -v
python -B tools/installer/check_layout.py
& ./tools/installer/verify_windows.ps1
python -B -X utf8 tools/check_offline.py
$exe = (Resolve-Path -LiteralPath 'dist/Windows-R52/CrazyLantern-R52-V7.4.3-Win64.exe').Path
$report = Join-Path (Get-Location).Path 'local/installer-preview'
Start-Process -FilePath $exe -ArgumentList @('--offline-check', ('"' + $report + '"')) -WindowStyle Hidden -Wait -PassThru
$diagnostics = Join-Path (Get-Location).Path 'local/card-diagnostics-preview'
Start-Process -FilePath $exe -ArgumentList @('--card-diagnostics-check', ('"' + $diagnostics + '"')) -WindowStyle Hidden -Wait -PassThru
```

`verify_windows.ps1` 读取本地编译的 EXE，核对 Windows 文件版本、内置清单和卡包的 SHA-256，并比对实际打包的中英文界面资源、安装与文件管理脚本。

安装助手的离线自检会渲染免费提醒、存储卡、机身 BOOT、操作记录、使用说明和关于软件等界面，加载内置工具和 39 个卡包文件，并在临时目录验证安装与移除。测试覆盖未连接相机及固件不匹配时独立管理卡片，以及相机操作仍须验证版本和身份。预览中的设备和版本均为模拟数据。

程序图标 `lantern.ico` 由 `Main.xaml` 中的冰晶图形 `Crystal` 生成。修改图形后运行 `python -B tools/installer/make_icon.py` 重新生成，再打包。

界面素材位于 `assets/`。街景采用《WHITE ALBUM2》的[无菜单背景 T0000.png](https://github.com/famadeuser/WhiteAlbum2_Unpaker/blob/bb450d69e6e75028f499d211dacb54ca62ee83f3/GRP/UI/T0000.png)（© Leaf / AQUAPLUS）。`portrait.png` 从所提供的插画截取，配乐为所提供的 `Answer-Chamber-v2.mp3`。素材随助手离线加载，退出时停止播放。

手动进入冬日主题时，助手播放一次由 `make_chime.py` 合成的原创确认音。两套主题在同一布局上叠化，飘雪持续约 2.8 秒，两项效果都遵循 Windows 的动画设置。自动恢复、切换页面或语言不会重复播放确认音，退出主题会停止飘雪和配乐。

存储卡工具仅在显式选择和检查后使用卷 GUID。卡标记沿用旧版的启动区备份格式。文件操作在用户确认后再次比对文件预览，卡上启动 BIN 仅查文件属性。机身操作使用固件提供的专用 BOOT 服务，修改前绑定先前查询的设备 ID，核实两侧状态和服务退出回执。用户已在机身上验证 BOOT 的开启和关闭操作。
