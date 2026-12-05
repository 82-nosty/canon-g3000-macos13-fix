[KO](./README.md) | [EN](./README.en.md) | **CH** | [JP](./README.ja.md)

# Canon G3000 系列 macOS 13+ 驱动安装失败修复工具

本工具用于在 macOS 13 (Ventura) 及更高版本上修复安装旧版佳能打印机驱动（`Ver. 16.40.1.0a`）时出现的 `PKInstallErrorDomain Code=112` 安装失败问题。

> **版权声明**：本仓库不包含也不重新分发任何佳能官方驱动文件，仅在用户本地电脑上对用户自行从佳能官网下载的原版安装包进行修补。

---

## 支持型号

`G3000` · `G3010` · `G3100` · `G3200` · `G3310` · `G3400` · `G3410` · `G3500` · `G3900` · `G3910` · `G3915`

> **注意**：激光一体机通用驱动（`CUPSPSMF`）不兼容上述喷墨机型，请务必按下方第 1 步下载 `G3000 series CUPS Printer Driver`。
>
> **环境说明**：本补丁已在 **Intel Mac + macOS 13** (`13.7.8`) 环境下验证。**Apple Silicon**（M1–M4 等）芯片 Mac 或其他 macOS 版本尚未测试，无法保证是否兼容或正常使用。

---

## 使用方法（3 步完成）

### 第 1 步：下载佳能官方原版驱动

1. 打开佳能亚洲官方支持页面：https://asia.canon/en/support/0100700002
2. 下载 `G3000 series CUPS Printer Driver Ver.16.40.1.0 (Mac)`（`mcpd-mac-g3000-16_40_1_0-ea21_3.dmg`），并保留在 `下载`（`Downloads`）文件夹中。

### 第 2 步：运行修补脚本

#### 方法 A：仅下载脚本文件运行
1. 打开 [`fix-g3000-macos13.sh`](./fix-g3000-macos13.sh) 页面，点击右上角 **Download raw file** 保存到 `下载` 文件夹。
2. 打开 **终端（Terminal）** 并运行以下命令：

```bash
cd ~/Downloads
chmod +x fix-g3000-macos13.sh
./fix-g3000-macos13.sh --lang ch
```

#### 方法 B：在终端中一键下载并运行
```bash
curl -fsSL https://raw.githubusercontent.com/82-nosty/canon-g3000-macos13-fix/main/fix-g3000-macos13.sh -o ~/Downloads/fix-g3000-macos13.sh
chmod +x ~/Downloads/fix-g3000-macos13.sh
~/Downloads/fix-g3000-macos13.sh --lang ch
```

- 日志语言参数：`--lang ko|en|ch|jp`（默认：`ko`）
- 指定其他路径：`./fix-g3000-macos13.sh --lang ch /路径/mcpd-mac-g3000-16_40_1_0-ea21_3.dmg`

运行完成后，会在 `下载` 文件夹中生成 `PrinterDriver_G3000_series_164001_fixed.pkg`。

### 第 3 步：安装修补后的驱动并添加打印机

双击 `下载` 文件夹中的 `PrinterDriver_G3000_series_164001_fixed.pkg` 直接安装即可。

如果系统提示“无法验证开发者”等安全警告而阻止打开，请使用以下任一方法安装：

1. **在访达（Finder）中安装**：右键（或 `Control` + 点击）`.pkg` 文件 → 选择 **打开**（若仍被拦截，请前往 `系统设置 → 隐私与安全性` 底部点击 `仍要打开`）。
2. **在终端中安装**：
   ```bash
   sudo installer -pkg ~/Downloads/PrinterDriver_G3000_series_164001_fixed.pkg -target /
   ```

安装完成后，前往 **系统设置 → 打印机与扫描仪 → 添加打印机、扫描仪或传真** 添加您的打印机。（如需手动选择驱动软件，请选择 `Canon G3000 series`。）

---

## 技术原理

从 macOS 13 开始，`sw_vers` 在 `ProductVersion:` 后输出两个制表符（`\t\t`），导致旧版安装脚本 `CIJScripts/systemversion` 与 `CIJScripts/CompareVersions2` 中的 `cut -f2` 返回空字符串，进而在 `postinstall` 阶段触发 `PKInstallErrorDomain Code=112` 错误。

`fix-g3000-macos13.sh` 通过 `pkgutil --expand` 解包，仅将上述 4 个脚本中的版本获取命令 `sw_vers | grep 'ProductVersion' | cut -f2` 替换为 `sw_vers -productVersion`，再使用 `pkgutil --flatten` 重新打包，不修改任何驱动二进制文件或 PPD 文件。

- **已验证的原版 DMG SHA-256**：`c70349786e1909788435c4da6eec8a8622fb71711807754a6a207c080e91d97b`

---

## 版权与免责声明

- **Canon 驱动版权**：佳能打印机驱动、PPD 及所有二进制文件的版权均归 Canon Inc. 所有。本项目不托管也不再分发任何专有软件。
- **脚本许可证**：本仓库脚本（[`fix-g3000-macos13.sh`](./fix-g3000-macos13.sh)）及文档基于 [MIT License](./LICENSE) 开源。
- **免责声明**：本工具为非官方修复脚本，使用本工具产生的一切后果由使用者自行承担。
