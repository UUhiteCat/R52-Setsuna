# 达芬奇 CRM 修复

如果 8K Open Gate 的原始 CRM 素材在 DaVinci Resolve 中使用 Full 解码时出现底部条带、花屏，而降低解码质量后显示正常，可以尝试这项可选修复。正常使用时无需安装。

这项功能只在 Windows 电脑上工作。无需连接相机、插入启动卡或准备固件。使用自己安装的 Resolve 和 Canon SDK，助手与仓库均不提供 Canon DLL。

## 使用安装助手

1. 保存工程并完全退出 DaVinci Resolve。进入 **更多 → 达芬奇 CRM 修复**。页面会自动检查默认安装位置。自定义安装时，点「选择 Resolve.exe…」。
2. 核对路径和右侧状态。已显示希望使用的修复版本时，无需再操作。安装目录需要管理员权限时，点「以管理员身份继续」，重新打开后会回到本页。
3. NVIDIA 用户通常选 **CPU + CUDA**。如果达芬奇的 GPU 处理模式为 OpenCL，可以选 **CPU + CUDA + OpenCL**。两者均包含 CPU 容量调整，不改变达芬奇的 GPU 偏好。
4. 点「应用修复」，核对确认框中的路径和模式。助手先在安装目录保存经校验的原件 `CrmSdk.dll.R52-original.bak`，再生成并替换 `CrmSdk.dll`。不会改动 `Resolve.exe`、`crxdec.dll`、素材或项目文件。
5. 打开测试工程，使用一段原始 CRM，关闭代理和优化媒体替代，检查 Camera RAW 的 Full 解码。检查画面底部、首尾帧和导出结果。若有异常或软件无法启动，请先还原。

**修改后的 DLL 原数字签名会失效，内存和显存占用也可能增加。** 若系统或宿主拒绝加载，请还原原件，保留系统原有的安全设置。

## 还原及升级

退出达芬奇，回到同一页点「还原原版」。助手会验证恢复后的文件，保留备份。如在更早的工具中使用过支持的修复版，助手也能按已知差异重建原件，必须与原件 SHA-256 完全一致。已有备份内容不匹配时停止操作，不覆盖备份。

若助手不可用，先退出达芬奇，核对备份的 SHA-256 和当前 SDK 版本后，使用同一安装版本的原件替换。也可以使用达芬奇官方安装程序修复安装。升级达芬奇后需重新检测，切勿把旧备份覆盖到其他版本。

## 兼容范围

旧项目使用 Windows 版 DaVinci Resolve Studio 21.0.4（Resolve.exe 21.0.4.5），组件为 Canon CrmSdk.dll 2.10.0.22。工具以 DLL 的完整文件摘要识别版本，版本号相同也可能有不同构建。未知文件只提示，不写入。原版摘要为

```text
75481252ed5e12a699a5e9732207552baab3fe9233fd686b1eed1f9e47bda3dc
```

这里的 **Full** 指解码质量。机身的 **OG Full** 和 **OG Binned** 指传感器采样模式。8K 59.94P 或 50P 使用 Binned 或 17:9 和轻量级 RAW。这项电脑修复不会开放机身不支持的帧率。

历史样片为 8192 × 5440 可见画面，存储范围 8224 × 5464。单帧 16 位 CFA 约需 89.9 MB，超过部分 72 MB 工作区的容量。修复调整指定工作区的容量，不能由这个差额断定所有异常都是缓冲区溢出。原样片涉及 23.98、24 和 25P。已有用户反馈 CUDA 路径有效，OpenCL 仅完成离线核对。8K 59.94P 的实际解码、长片和导出效果仍需按素材确认。

## 单独使用脚本

[脚本源码](../tools/resolve_crm.py) 只依赖 Python 3.12 标准库。在仓库根目录运行，默认仅读取状态。需要更改时关闭达芬奇，在有安装目录写权限的 PowerShell 中选用相应命令。

```powershell
# 检查默认安装目录
python -B -X utf8 tools/resolve_crm.py

# 检查自定义目录。后续命令也可以加同一个 --folder 参数
$resolve = Read-Host '请输入 DaVinci Resolve 安装目录的完整路径'
python -B -X utf8 tools/resolve_crm.py --folder $resolve

# 选择其中一种修复
python -B -X utf8 tools/resolve_crm.py --apply cuda --confirm
python -B -X utf8 tools/resolve_crm.py --apply opencl --confirm

# 还原
python -B -X utf8 tools/resolve_crm.py --restore --confirm
```
