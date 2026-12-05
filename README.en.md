[KO](./README.md) | **EN** | [CH](./README.zh.md) | [JP](./README.ja.md)

# Canon G3000 Series macOS 13+ Driver Installer Fix

A local patch script that fixes the `PKInstallErrorDomain Code=112` installation failure on macOS 13 (Ventura) and later when installing the legacy Canon printer driver (`Ver. 16.40.1.0a`).

> **Copyright Notice**: This repository does not include or redistribute any Canon driver binaries. It only patches the official installer downloaded by the user locally on their own Mac.

---

## Supported Models

`G3000` · `G3010` · `G3100` · `G3200` · `G3310` · `G3400` · `G3410` · `G3500` · `G3900` · `G3910` · `G3915`

> **Note**: Laser multifunction unified drivers (`CUPSPSMF`) are not compatible with these inkjet models. Make sure to download the `G3000 series CUPS Printer Driver` in Step 1 below.
>
> **Compatibility**: Verified on **Intel Mac + macOS 13** (`13.7.8`). Compatibility on **Apple Silicon** (M1–M4, etc.) Macs or other macOS versions is untested and not guaranteed.

---

## Quick Start (3 Steps)

### Step 1. Download the Official Canon Driver

1. Visit Canon's official support page: https://asia.canon/en/support/0100700002
2. Download `G3000 series CUPS Printer Driver Ver.16.40.1.0 (Mac)` (`mcpd-mac-g3000-16_40_1_0-ea21_3.dmg`) and leave it in your `Downloads` folder.

### Step 2. Run the Patch Script

#### Option A: Download only the script file
1. Open [`fix-g3000-macos13.sh`](./fix-g3000-macos13.sh) and click **Download raw file** to save it to your `Downloads` folder.
2. Open **Terminal** and run:

```bash
cd ~/Downloads
chmod +x fix-g3000-macos13.sh
./fix-g3000-macos13.sh --lang en
```

#### Option B: Download and run in Terminal
```bash
curl -fsSL https://raw.githubusercontent.com/82-nosty/canon-g3000-macos13-fix/main/fix-g3000-macos13.sh -o ~/Downloads/fix-g3000-macos13.sh
chmod +x ~/Downloads/fix-g3000-macos13.sh
~/Downloads/fix-g3000-macos13.sh --lang en
```

- Log language options: `--lang ko|en|ch|jp` (default: `ko`)
- Custom DMG path: `./fix-g3000-macos13.sh --lang en /path/to/mcpd-mac-g3000-16_40_1_0-ea21_3.dmg`

When finished, `PrinterDriver_G3000_series_164001_fixed.pkg` will be created in your `Downloads` folder.

### Step 3. Install the Patched Driver and Add Your Printer

Double-click `PrinterDriver_G3000_series_164001_fixed.pkg` in your `Downloads` folder to install.

If macOS blocks the installer with an "Unidentified Developer" warning, use one of the following methods:

1. **Finder**: Right-click (or `Control` + click) the `.pkg` file → **Open** (if still blocked, go to `System Settings → Privacy & Security` and click `Open Anyway`).
2. **Terminal**:
   ```bash
   sudo installer -pkg ~/Downloads/PrinterDriver_G3000_series_164001_fixed.pkg -target /
   ```

After installation, open **System Settings → Printers & Scanners → Add Printer, Scanner, or Fax** and add your printer. (If prompted to choose software, select `Canon G3000 series`.)

---

## Technical Summary

Starting in macOS 13, `sw_vers` outputs two tabs (`\t\t`) after `ProductVersion:`. The legacy `CIJScripts/systemversion` and `CIJScripts/CompareVersions2` scripts use `cut -f2`, which returns an empty string and causes `PKInstallErrorDomain Code=112` during `postinstall`.

`fix-g3000-macos13.sh` expands the package with `pkgutil --expand`, replaces `sw_vers | grep 'ProductVersion' | cut -f2` with `sw_vers -productVersion` in those 4 script files, and repackages with `pkgutil --flatten`. Driver binaries and PPD files are untouched.

- **Verified original DMG SHA-256**: `c70349786e1909788435c4da6eec8a8622fb71711807754a6a207c080e91d97b`

---

## Copyright & Disclaimer

- **Canon Driver Copyright**: All Canon printer drivers, PPDs, and binaries belong to Canon Inc. This project does not host or redistribute proprietary software.
- **Script License**: [`fix-g3000-macos13.sh`](./fix-g3000-macos13.sh) and documentation are licensed under the [MIT License](./LICENSE).
- **Disclaimer**: This is an unofficial patch tool; use at your own risk.
