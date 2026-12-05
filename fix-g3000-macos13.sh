#!/usr/bin/env bash
set -euo pipefail

# Canon G3000 series (G3915 etc.) macOS 13+ installer fix (PKInstallErrorDomain 112)
# Supported log languages: ko (default), en, ch (zh), jp (ja)

EXPECTED_DMG_SHA256="c70349786e1909788435c4da6eec8a8622fb71711807754a6a207c080e91d97b"
OUT_PKG="${HOME}/Downloads/PrinterDriver_G3000_series_164001_fixed.pkg"

LANG_CODE="${CANON_FIX_LANG:-ko}"
INPUT_PATH=""
MOUNT_POINT=""
WORK_DIR=""

normalize_lang() {
    local raw
    raw="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
    case "${raw}" in
        ko|kr|korean) echo "ko" ;;
        en|us|english) echo "en" ;;
        ch|zh|zh-cn|cn|chinese) echo "ch" ;;
        jp|ja|japanese) echo "jp" ;;
        *) return 1 ;;
    esac
}

msg() {
    local key="$1"
    case "${LANG_CODE}:${key}" in
        ko:err_lang) echo "오류: 지원하지 않는 언어입니다. (ko, en, ch, jp 중 선택)" ;;
        en:err_lang) echo "Error: Unsupported language. Choose from: ko, en, ch, jp" ;;
        ch:err_lang) echo "错误：不支持的语言。（请从 ko, en, ch, jp 中选择）" ;;
        jp:err_lang) echo "エラー: サポートされていない言語です。（ko, en, ch, jp から選択してください）" ;;

        ko:err_no_dmg) echo "오류: 캐논 G3000 드라이버 DMG 파일을 찾을 수 없습니다." ;;
        en:err_no_dmg) echo "Error: Canon G3000 driver DMG file not found." ;;
        ch:err_no_dmg) echo "错误：未找到 Canon G3000 驱动 DMG 文件。" ;;
        jp:err_no_dmg) echo "エラー: Canon G3000 ドライバーの DMG ファイルが見つかりません。" ;;

        ko:err_download_hint) echo "먼저 캐논 공식 페이지에서 다운로드한 뒤 실행하거나, 파일 경로를 인자로 넘겨주세요." ;;
        en:err_download_hint) echo "Download it from Canon's official site first, or pass the file path as an argument." ;;
        ch:err_download_hint) echo "请先从佳能官网下载后再运行，或将文件路径作为参数传入。" ;;
        jp:err_download_hint) echo "先にキヤノン公式サイトからダウンロードして実行するか、ファイルパスを引数として指定してください。" ;;

        ko:step1) echo "[1/5] 입력 파일 확인:" ;;
        en:step1) echo "[1/5] Checking input file:" ;;
        ch:step1) echo "[1/5] 检查输入文件:" ;;
        jp:step1) echo "[1/5] 入力ファイルを確認中:" ;;

        ko:sha_ok) echo "      SHA-256 일치 확인 (16.40.1.0a 공식 원본)" ;;
        en:sha_ok) echo "      SHA-256 verified (official 16.40.1.0a)" ;;
        ch:sha_ok) echo "      SHA-256 校验通过（16.40.1.0a 官方原版）" ;;
        jp:sha_ok) echo "      SHA-256 一致確認（16.40.1.0a 公式オリジナル）" ;;

        ko:sha_diff) echo "      참고: SHA-256이 알려진 16.40.1.0a와 다릅니다" ;;
        en:sha_diff) echo "      Note: SHA-256 differs from known 16.40.1.0a" ;;
        ch:sha_diff) echo "      提示：SHA-256 与已知的 16.40.1.0a 不同" ;;
        jp:sha_diff) echo "      参考: SHA-256 が既知の 16.40.1.0a と異なります" ;;

        ko:err_ext) echo "오류: .dmg 또는 .pkg 파일만 지원합니다." ;;
        en:err_ext) echo "Error: Only .dmg or .pkg files are supported." ;;
        ch:err_ext) echo "错误：仅支持 .dmg 或 .pkg 文件。" ;;
        jp:err_ext) echo "エラー: .dmg または .pkg ファイルのみサポートしています。" ;;

        ko:err_no_pkg) echo "오류: 이미지 내부에서 .pkg 설치 파일을 찾지 못했습니다." ;;
        en:err_no_pkg) echo "Error: Could not find a .pkg installer inside the disk image." ;;
        ch:err_no_pkg) echo "错误：未在镜像内找到 .pkg 安装文件。" ;;
        jp:err_no_pkg) echo "エラー: ディスクイメージ内に .pkg インストーラーが見つかりませんでした。" ;;

        ko:step2) echo "[2/5] 패키지 추출 중..." ;;
        en:step2) echo "[2/5] Extracting package..." ;;
        ch:step2) echo "[2/5] 正在解包安装程序..." ;;
        jp:step2) echo "[2/5] パッケージを展開中..." ;;

        ko:step3) echo "[3/5] macOS 13+ sw_vers 파싱 버그 패치 중..." ;;
        en:step3) echo "[3/5] Patching macOS 13+ sw_vers parsing bug..." ;;
        ch:step3) echo "[3/5] 正在修补 macOS 13+ sw_vers 解析错误..." ;;
        jp:step3) echo "[3/5] macOS 13+ sw_vers 解析バグを修正中..." ;;

        ko:err_no_scripts) echo "오류: 패치할 CIJScripts 파일을 찾지 못했습니다. 지원되지 않는 패키지 구조일 수 있습니다." ;;
        en:err_no_scripts) echo "Error: No CIJScripts files found to patch. Unsupported package structure." ;;
        ch:err_no_scripts) echo "错误：未找到可修补的 CIJScripts 文件，可能是不受支持的安装包结构。" ;;
        jp:err_no_scripts) echo "エラー: 修正対象の CIJScripts ファイルが見つかりません。非対応のパッケージ構造の可能性があります。" ;;

        ko:err_ver_test) echo "오류: 패치 후 버전 인식 테스트에 실패했습니다." ;;
        en:err_ver_test) echo "Error: Version detection test failed after patching." ;;
        ch:err_ver_test) echo "错误：修补后的系统版本识别测试失败。" ;;
        jp:err_ver_test) echo "エラー: パッチ後のバージョン認識テストに失敗しました。" ;;

        ko:patch_ok) echo "      패치 검증 완료 (인식된 macOS 버전: %s, 수정 파일: %s개)" ;;
        en:patch_ok) echo "      Patch verified (detected macOS version: %s, patched files: %s)" ;;
        ch:patch_ok) echo "      修补验证完成（识别到的 macOS 版本: %s，已修改文件: %s 个）" ;;
        jp:patch_ok) echo "      パッチ検証完了（認識された macOS バージョン: %s、修正ファイル: %s 件）" ;;

        ko:step4) echo "[4/5] 수정된 설치 패키지 생성 중..." ;;
        en:step4) echo "[4/5] Building fixed installer package..." ;;
        ch:step4) echo "[4/5] 正在生成修复后的安装包..." ;;
        jp:step4) echo "[4/5] 修正済みインストールパッケージを作成中..." ;;

        ko:step5) echo "[5/5] 완료:" ;;
        en:step5) echo "[5/5] Done:" ;;
        ch:step5) echo "[5/5] 完成:" ;;
        jp:step5) echo "[5/5] 完了:" ;;

        ko:inst_title) echo "=== 설치 방법 ===" ;;
        en:inst_title) echo "=== How to Install ===" ;;
        ch:inst_title) echo "=== 安装方法 ===" ;;
        jp:inst_title) echo "=== インストール方法 ===" ;;

        ko:inst_desc) echo "더블클릭으로 바로 설치를 진행하세요. 만약 보안 경고가 뜨며 열리지 않는다면 아래 방법을 사용하세요." ;;
        en:inst_desc) echo "Double-click the package to install. If a security warning blocks it, use one of the methods below:" ;;
        ch:inst_desc) echo "请双击安装包直接安装。如果系统弹出安全警告阻止打开，请使用以下方法之一：" ;;
        jp:inst_desc) echo "パッケージをダブルクリックしてインストールしてください。セキュリティ警告で開けない場合は以下の方法をお試しください：" ;;

        ko:inst_1) echo "  1) Finder에서 %s 를 우클릭(Control+클릭) -> [열기] 선택 후 설치" ;;
        en:inst_1) echo "  1) Right-click (Control+click) %s in Finder -> [Open]" ;;
        ch:inst_1) echo "  1) 在访达中右键（Control+点击）%s -> 选择 [打开]" ;;
        jp:inst_1) echo "  1) Finder で %s を右クリック（Control+クリック）-> [開く]" ;;

        ko:inst_2) echo "  2) 또는 터미널에서 실행: sudo installer -pkg \"%s\" -target /" ;;
        en:inst_2) echo "  2) Or run in Terminal: sudo installer -pkg \"%s\" -target /" ;;
        ch:inst_2) echo "  2) 或在终端中运行: sudo installer -pkg \"%s\" -target /" ;;
        jp:inst_2) echo "  2) またはターミナルで実行: sudo installer -pkg \"%s\" -target /" ;;
    esac
}

cleanup() {
    if [[ -n "${MOUNT_POINT}" && -d "${MOUNT_POINT}" ]]; then
        hdiutil detach "${MOUNT_POINT}" -quiet 2>/dev/null || true
    fi
    if [[ -n "${WORK_DIR}" && -d "${WORK_DIR}" ]]; then
        rm -rf "${WORK_DIR}"
    fi
}
trap cleanup EXIT

usage() {
    case "${LANG_CODE}" in
        en)
            cat <<EOF
Usage:
  ./fix-g3000-macos13.sh [--lang ko|en|ch|jp] [DMG or PKG path]

Options:
  -l, --lang <lang>   Log language: ko (default), en, ch, jp
  -h, --help          Show this help

If path is omitted, searches for mcpd-mac-g3000-*.dmg in ~/Downloads.
EOF
            ;;
        ch)
            cat <<EOF
用法:
  ./fix-g3000-macos13.sh [--lang ko|en|ch|jp] [DMG 或 PKG 路径]

选项:
  -l, --lang <lang>   日志语言: ko (默认), en, ch, jp
  -h, --help          显示此帮助信息

省略路径时，将自动在 ~/Downloads 中查找 mcpd-mac-g3000-*.dmg。
EOF
            ;;
        jp)
            cat <<EOF
使い方:
  ./fix-g3000-macos13.sh [--lang ko|en|ch|jp] [DMG または PKG のパス]

オプション:
  -l, --lang <lang>   ログ表示言語: ko (デフォルト), en, ch, jp
  -h, --help          ヘルプを表示

パスを省略すると ~/Downloads から mcpd-mac-g3000-*.dmg を自動検索します。
EOF
            ;;
        *)
            cat <<EOF
사용법:
  ./fix-g3000-macos13.sh [--lang ko|en|ch|jp] [DMG 또는 PKG 경로]

옵션:
  -l, --lang <lang>   로그 표시 언어: ko (기본값), en, ch, jp
  -h, --help          도움말 표시

경로를 생략하면 ~/Downloads 에서 mcpd-mac-g3000-*.dmg 파일을 자동으로 찾습니다.
EOF
            ;;
    esac
}

if ! LANG_CODE="$(normalize_lang "${LANG_CODE}")"; then
    LANG_CODE="ko"
fi

while [[ $# -gt 0 ]]; do
    case "$1" in
        -h|--help)
            usage
            exit 0
            ;;
        -l|--lang)
            if [[ $# -lt 2 ]]; then
                msg err_lang >&2
                exit 1
            fi
            if ! LANG_CODE="$(normalize_lang "$2")"; then
                LANG_CODE="ko"
                msg err_lang >&2
                exit 1
            fi
            shift 2
            ;;
        --lang=*)
            if ! LANG_CODE="$(normalize_lang "${1#*=}")"; then
                LANG_CODE="ko"
                msg err_lang >&2
                exit 1
            fi
            shift
            ;;
        *)
            INPUT_PATH="$1"
            shift
            ;;
    esac
done

# 1. 입력 파일 탐색
if [[ -z "${INPUT_PATH}" ]]; then
    INPUT_PATH="$(find "${HOME}/Downloads" -maxdepth 1 -iname "mcpd-mac-g3000-*.dmg" | head -n 1 || true)"
fi

if [[ -z "${INPUT_PATH}" || ! -e "${INPUT_PATH}" ]]; then
    msg err_no_dmg >&2
    msg err_download_hint >&2
    echo "  https://asia.canon/en/support/0100700002" >&2
    exit 1
fi

echo "$(msg step1) ${INPUT_PATH}"

WORK_DIR="$(mktemp -d)"
PKG_SOURCE=""

# 2. DMG 마운트 또는 PKG 직접 사용
if [[ "${INPUT_PATH}" == *.dmg ]]; then
    ACTUAL_SHA="$(shasum -a 256 "${INPUT_PATH}" | awk '{print $1}')"
    if [[ "${ACTUAL_SHA}" == "${EXPECTED_DMG_SHA256}" ]]; then
        msg sha_ok
    else
        echo "$(msg sha_diff) (${ACTUAL_SHA})"
    fi

    MOUNT_POINT="${WORK_DIR}/mnt"
    mkdir -p "${MOUNT_POINT}"
    hdiutil attach -readonly -nobrowse -mountpoint "${MOUNT_POINT}" "${INPUT_PATH}" >/dev/null
    PKG_SOURCE="$(find "${MOUNT_POINT}" -maxdepth 2 -iname "*.pkg" | head -n 1 || true)"
elif [[ "${INPUT_PATH}" == *.pkg ]]; then
    PKG_SOURCE="${INPUT_PATH}"
else
    msg err_ext >&2
    exit 1
fi

if [[ -z "${PKG_SOURCE}" || ! -e "${PKG_SOURCE}" ]]; then
    msg err_no_pkg >&2
    exit 1
fi

# 3. 패키지 확장
msg step2
EXPANDED_DIR="${WORK_DIR}/expanded"
pkgutil --expand "${PKG_SOURCE}" "${EXPANDED_DIR}"

# 4. 스크립트 패치
msg step3
PATCHED_COUNT=0
for subpkg in "G3000.pkg" "CIJUSBLoad.pkg"; do
    for script in "systemversion" "CompareVersions2"; do
        TARGET="${EXPANDED_DIR}/${subpkg}/Scripts/CIJScripts/${script}"
        if [[ -f "${TARGET}" ]]; then
            sed -i '' "s#sw_vers | grep 'ProductVersion' | cut -f2#sw_vers -productVersion#g" "${TARGET}"
            PATCHED_COUNT=$((PATCHED_COUNT + 1))
        fi
    done
done

if [[ "${PATCHED_COUNT}" -eq 0 ]]; then
    msg err_no_scripts >&2
    exit 1
fi

# 패치 검증
DETECTED_VER="$("${EXPANDED_DIR}/G3000.pkg/Scripts/CIJScripts/systemversion")"
if [[ -z "${DETECTED_VER}" ]]; then
    msg err_ver_test >&2
    exit 1
fi
printf "$(msg patch_ok)\n" "${DETECTED_VER}" "${PATCHED_COUNT}"

# 5. 재패키징
msg step4
rm -f "${OUT_PKG}"
pkgutil --flatten "${EXPANDED_DIR}" "${OUT_PKG}"

echo "$(msg step5) ${OUT_PKG}"
echo ""
msg inst_title
msg inst_desc
printf "$(msg inst_1)\n" "${OUT_PKG}"
printf "$(msg inst_2)\n" "${OUT_PKG}"
