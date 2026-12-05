[KO](./README.md) | [EN](./README.en.md) | [CH](./README.zh.md) | **JP**

# Canon G3000 シリーズ macOS 13+ ドライバーインストールエラー修正ツール

macOS 13 (Ventura) 以降で旧型キヤノンプリンタードライバー（`Ver. 16.40.1.0a`）をインストールする際、最終段階で `PKInstallErrorDomain Code=112` エラーが発生して失敗する問題を修正するローカルパッチスクリプトです。

> **著作権について**: 本リポジトリにはキヤノンの公式ドライバーファイルは一切含まれていません。ユーザーがキヤノン公式サイトから直接ダウンロードした元のインストーラーを、ご自身の Mac ローカル環境内でのみ修正します。

---

## 対応モデル

`G3000` · `G3010` · `G3100` · `G3200` · `G3310` · `G3400` · `G3410` · `G3500` · `G3900` · `G3910` · `G3915`

> **注意**: レーザー複合機向けの統合ドライバー（`CUPSPSMF`）は上記のインクジェット機種には対応していません。必ず下記ステップ 1 の `G3000 series CUPS Printer Driver` をダウンロードしてください。
>
> **対応環境について**: 本パッチは **Intel Mac + macOS 13** (`13.7.8`) 環境を基準に動作確認しています。**Apple Silicon** (M1〜M4 など) 搭載 Mac やその他の macOS バージョンでの動作は未確認のため、サポート対象外（動作保証なし）となります。

---

## 手順（3 ステップ）

### ステップ 1. キヤノン公式ドライバーをダウンロード

1. キヤノンアジア公式サポートページにアクセスします: https://asia.canon/en/support/0100700002
2. `G3000 series CUPS Printer Driver Ver.16.40.1.0 (Mac)`（`mcpd-mac-g3000-16_40_1_0-ea21_3.dmg`）をダウンロードし、`ダウンロード`（`Downloads`）フォルダにそのまま保存します。

### ステップ 2. パッチスクリプトを実行

#### 方法 A: スクリプトファイルのみ直接ダウンロードして実行
1. [`fix-g3000-macos13.sh`](./fix-g3000-macos13.sh) ページ右上の **Download raw file** をクリックし、`ダウンロード` フォルダに保存します。
2. **ターミナル（Terminal）** を開き、以下を実行します。

```bash
cd ~/Downloads
chmod +x fix-g3000-macos13.sh
./fix-g3000-macos13.sh --lang jp
```

#### 方法 B: ターミナルから一括ダウンロードして実行
```bash
curl -fsSL https://raw.githubusercontent.com/82-nosty/canon-g3000-macos13-fix/main/fix-g3000-macos13.sh -o ~/Downloads/fix-g3000-macos13.sh
chmod +x ~/Downloads/fix-g3000-macos13.sh
~/Downloads/fix-g3000-macos13.sh --lang jp
```

- ログ表示言語オプション: `--lang ko|en|ch|jp`（デフォルト: `ko`）
- 別のパスを指定する場合: `./fix-g3000-macos13.sh --lang jp /パス/mcpd-mac-g3000-16_40_1_0-ea21_3.dmg`

完了すると、`ダウンロード` フォルダに `PrinterDriver_G3000_series_164001_fixed.pkg` が作成されます。

### ステップ 3. 修正済みドライバーのインストールとプリンター登録

`ダウンロード` フォルダに作成された `PrinterDriver_G3000_series_164001_fixed.pkg` をダブルクリックしてインストールしてください。

「開発元を検証できないため開けません」などのセキュリティ警告が表示された場合は、以下のいずれかの方法でインストールしてください。

1. **Finder からインストール**: ファイルを右クリック（または `Control` + クリック）→ **開く**（それでも開けない場合は `システム設定 → プライバシーとセキュリティ` 下部の `このまま開く` をクリック）。
2. **ターミナルからインストール**:
   ```bash
   sudo installer -pkg ~/Downloads/PrinterDriver_G3000_series_164001_fixed.pkg -target /
   ```

インストール後、**システム設定 → プリンタとスキャナ → プリンタ、スキャナ、またはファクスを追加** からプリンターを登録してください。（ドライバーの選択が必要な場合は `Canon G3000 series` を選択します。）

---

## 技術概要

macOS 13 以降では `sw_vers` の `ProductVersion:` の後にタブが 2 つ（`\t\t`）出力されるため、旧インストーラー内の `CIJScripts/systemversion` および `CIJScripts/CompareVersions2` が `cut -f2` で空文字を取得し、`postinstall` 時に `PKInstallErrorDomain Code=112` エラーが発生します。

`fix-g3000-macos13.sh` は `pkgutil --expand` で展開後、該当 4 ファイルの `sw_vers | grep 'ProductVersion' | cut -f2` を `sw_vers -productVersion` に書き換え、`pkgutil --flatten` で再パッケージ化します。ドライバーバイナリや PPD ファイルは一切変更しません。

- **検証済みオリジナル DMG SHA-256**: `c70349786e1909788435c4da6eec8a8622fb71711807754a6a207c080e91d97b`

---

## 著作権および免責事項

- **Canon ドライバーの著作権**: キヤノン製プリンタードライバー、PPD、およびバイナリの著作権は Canon Inc. に帰属します。本プロジェクトはプロプライエタリソフトウェアのホスティングおよび再配布を行いません。
- **スクリプトのライセンス**: 本リポジトリのスクリプト（[`fix-g3000-macos13.sh`](./fix-g3000-macos13.sh)）およびドキュメントは [MIT License](./LICENSE) に準拠します。
- **免責事項**: 本ツールは非公式のパッチスクリプトです。使用によって生じた結果について、作者は一切の責任を負いません。
