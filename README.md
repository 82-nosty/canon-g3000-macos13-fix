**KO** | [EN](./README.en.md) | [CH](./README.zh.md) | [JP](./README.ja.md)

# Canon G3000 시리즈 macOS 13+ 드라이버 설치 오류 해결

macOS 13(Ventura) 이상에서 구형 캐논 프린터 드라이버(`Ver. 16.40.1.0a`) 설치 시 마지막 단계에서 `PKInstallErrorDomain Code=112` 오류가 나며 실패하는 문제를 해결하는 로컬 패치 도구입니다.

> **저작권 안내**: 이 저장소는 캐논의 공식 드라이버 파일을 포함하거나 재배포하지 않습니다. 사용자가 캐논 공식 사이트에서 직접 내려받은 원본 설치 파일을 본인의 Mac 내부에서만 수정합니다.

---

## 지원 모델

`G3000` · `G3010` · `G3100` · `G3200` · `G3310` · `G3400` · `G3410` · `G3500` · `G3900` · `G3910` · `G3915`

> **주의**: 캐논코리아 자료실의 `[Mac] 통합 드라이버 (버전 4.8.10).dmg` (`CUPSPSMF`)는 사무용 레이저 복합기 전용이므로 호환되지 않습니다. 반드시 아래 1단계의 `G3000 series CUPS Printer Driver`를 받아야 합니다.
>
> **환경 안내**: 본 패치는 **Intel Mac + macOS 13** (`13.7.8`) 환경 기준으로 검증되었습니다. **Apple Silicon** (M1~M4 등) Mac이나 다른 macOS 버전에서의 정상 동작 여부는 확인되지 않아 지원 여부를 보장하지 않습니다.

---

## 따라하기 (3단계)

### 1단계. 캐논 공식 드라이버 다운로드

1. 캐논 아시아 공식 지원 페이지에 접속합니다: https://asia.canon/en/support/0100700002
2. `G3000 series CUPS Printer Driver Ver.16.40.1.0 (Mac)` (`mcpd-mac-g3000-16_40_1_0-ea21_3.dmg`) 파일을 내려받아 `다운로드(Downloads)` 폴더에 그대로 둡니다.

### 2단계. 패치 스크립트 실행

#### 방법 A: 스크립트 파일만 직접 내려받기
1. [`fix-g3000-macos13.sh`](./fix-g3000-macos13.sh) 페이지에서 오른쪽 위 **Download raw file** 버튼을 눌러 `다운로드` 폴더에 저장합니다.
2. **터미널(Terminal)** 앱을 열고 아래 명령어를 붙여넣습니다.

```bash
cd ~/Downloads
chmod +x fix-g3000-macos13.sh
./fix-g3000-macos13.sh
```

#### 방법 B: 터미널에서 한 번에 내려받아 실행하기
```bash
curl -fsSL https://raw.githubusercontent.com/82-nosty/canon-g3000-macos13-fix/main/fix-g3000-macos13.sh -o ~/Downloads/fix-g3000-macos13.sh
chmod +x ~/Downloads/fix-g3000-macos13.sh
~/Downloads/fix-g3000-macos13.sh
```

- 로그 언어 변경: `--lang ko|en|ch|jp` 옵션 지원 (기본값: `ko`)
- 다른 경로의 파일 지정: `./fix-g3000-macos13.sh /경로/mcpd-mac-g3000-16_40_1_0-ea21_3.dmg`

실행이 끝나면 `다운로드` 폴더에 `PrinterDriver_G3000_series_164001_fixed.pkg` 파일이 생성됩니다.

### 3단계. 수정된 드라이버 설치 및 프린터 등록

`다운로드` 폴더에 생성된 `PrinterDriver_G3000_series_164001_fixed.pkg` 파일을 더블클릭하여 설치를 진행하세요.

만약 "확인되지 않은 개발자" 등 보안 경고가 뜨며 열리지 않는다면 아래 방법 중 하나로 설치해 주세요.

1. **Finder에서 설치**: 파일을 우클릭(또는 `Control` + 클릭) → **열기** 클릭 (여전히 차단되면 `시스템 설정 → 개인정보 보호 및 보안` 하단의 `확인 없이 열기` 클릭)
2. **터미널에서 설치**:
   ```bash
   sudo installer -pkg ~/Downloads/PrinterDriver_G3000_series_164001_fixed.pkg -target /
   ```

설치 후 **시스템 설정 → 프린터 및 스캐너 → 프린터, 스캐너 또는 팩스 추가**에서 프린터를 등록하세요. (소프트웨어 선택이 필요하면 `Canon G3000 series`를 선택합니다.)

---

## 왜 이런 오류가 나나요? (기술 참고)

macOS 13부터 `sw_vers` 출력의 `ProductVersion:` 뒤에 탭이 2개(`\t\t`) 들어가면서, 구형 설치 스크립트(`CIJScripts/systemversion`, `CIJScripts/CompareVersions2`)의 `cut -f2`가 빈 문자열을 반환해 `postinstall` 단계에서 `PKInstallErrorDomain Code=112` 오류가 발생합니다.

`fix-g3000-macos13.sh`는 `pkgutil --expand`로 패키지를 풀어 아래 4개 파일의 버전 조회 구문만 수정한 뒤 `pkgutil --flatten`으로 재패키징합니다. 드라이버 바이너리와 PPD 파일은 수정하지 않습니다.

- **대상**: `G3000.pkg` / `CIJUSBLoad.pkg` 내 `Scripts/CIJScripts/systemversion`, `CompareVersions2`
- **변경**: `sw_vers | grep 'ProductVersion' | cut -f2` → `sw_vers -productVersion`
- **검증된 원본 SHA-256**: `c70349786e1909788435c4da6eec8a8622fb71711807754a6a207c080e91d97b`

---

## 저작권 및 면책 (Copyright & Disclaimer)

- **Canon 드라이버 저작권**: Canon 프린터 드라이버, PPD 및 패키지 내 모든 바이너리의 저작권은 Canon Inc.에 있습니다. 본 프로젝트는 독점 소프트웨어를 호스팅하거나 재배포하지 않습니다.
- **스크립트 라이선스**: 본 저장소의 스크립트([`fix-g3000-macos13.sh`](./fix-g3000-macos13.sh)) 및 문서는 [MIT License](./LICENSE)를 따릅니다.
- **면책**: 본 도구는 비공식 패치 스크립트이며, 사용 결과에 대한 책임은 사용자 본인에게 있습니다.
