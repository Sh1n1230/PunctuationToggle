# CLAUDE.md

このリポジトリで作業するときの要点（AI のコーディングエージェント向けの指示は、このファイルと、ここから参照するスキル（`.claude/skills/`）だけに書く。AGENTS.md はここを参照するだけ）。ビルド・テスト・コーディング規約・リリースの詳細は [CONTRIBUTING.md](CONTRIBUTING.md) にあり、そちらが正。ここには、それを読んだうえで間違えやすい点だけを書く。

## 全体の構成

- 同じ機能（切り替えキーの単独押しで、日本語入力の句読点を「、。」⇔「，．」に切り替える常駐アプリ）を、macOS 版（Swift）と Windows 版（C#）で別々に実装している。

## macOS 版と Windows 版の対応

判定ロジックは両 OS で同じ仕様を保つ。片方を変えたら、もう片方とテストも揃える。

| 役割 | macOS（`macOS/PunctuationToggle/`） | Windows（`Windows/`） |
|---|---|---|
| OS に依存しない判定（テスト対象） | `Core/` | `PunctuationToggle.Core/` |
| 入力の抽象 | `Core/KeyboardInput.swift`（修飾キーは `modifierChanged`） | `KeyboardInput.cs`（修飾キーも `KeyDown`/`KeyUp`、リピートあり） |
| 単独押しの検出 | `Core/TriggerKeyDetector.swift` | `TriggerKeyDetector.cs` |
| 設定画面でのキーの読み取り | `Core/TriggerKeyCapture.swift` | `TriggerKeyCapture.cs` |
| 選べるキー | `Core/TriggerKey.swift`（修飾キー9・英数・かな・F1〜F20） | `TriggerKey.cs`（修飾キー8・変換など5・F1〜F24） |
| OS の入力 → `KeyboardInput` | `KeyboardMonitor.swift`（CGEventTap） | `PunctuationToggle/KeyboardHook.cs`（低レベルフック） |
| メニューバー・タスクトレイの句読点の描画 | `StatusItemImageRenderer.swift`（大きさの決め方は `Core/SymbolIconLayout.swift`） | `PunctuationToggle/TrayIconRenderer.cs`（大きさの決め方も同じファイルの `MeasureLayout`） |
| 句読点設定の読み書き | `JapaneseInputPunctuation.swift`（非公開の設定キーと通知） | `PunctuationToggle/MicrosoftImeSettings.cs` + `MicrosoftImeOption1.cs`（レジストリ option1 のビット16〜17） |
| 切り替えキーの保存 | `TriggerKeyStore.swift`（UserDefaults） | `PunctuationToggle/AppSettings.cs`（HKCU） |
| テスト | `macOS/Tests/`（Swift Testing） | `PunctuationToggle.Tests/`（xUnit。Core）、`PunctuationToggle.WindowsTests/`（レジストリまわり。Windows だけ） |
| 共通のテストベクタ | `testdata/trigger_key_vectors.json`（`TriggerKeyVectorTests.swift`） | 同じファイル（`TriggerKeyVectorTests.cs`） |

- 依存の向きは「アプリ本体 → Core」の一方向。Core から OS の API（AppKit、CoreGraphics、Win32、レジストリ）を使わない。
- macOS 版はアプリも `swift test` も既定のアクター隔離がメインアクター。Core の型には `nonisolated` を付ける（付けないとテストの引数などから使えない）。
- macOS 版も警告をエラーにしている（アプリは `SWIFT_TREAT_WARNINGS_AS_ERRORS`、Core は `Package.swift` の `treatAllWarnings`）。
- 判定の仕様を変えるときは、先に Core のテストを追加・修正する。両 OS に共通の判定は `testdata/trigger_key_vectors.json` に書く（両方のテストが読む）。

## 文書とレビュー

- 文書（README・docs・CONTRIBUTING・CHANGELOG、Issue と Pull Request の本文）を書くときや直すときは、[`.claude/skills/japanese-tech-writing/SKILL.md`](.claude/skills/japanese-tech-writing/SKILL.md) の規範に従う。k16shikano の gist（版は SKILL.md の `metadata`）をそのまま入れたもので、技術書の原稿を主な対象にしている。CONTRIBUTING.md の文書の決まり（易しい「です・ます」、硬い言い回しや難しい漢語を避ける）と食い違うときは、CONTRIBUTING.md を優先する。
- Pull Request のレビューのコメントには、CONTRIBUTING.md の「レビューのコメント」にある Conventional Comments のラベルを付ける。

## 作業時の注意

- コメント・テスト名・ユーザーに表示する文字列は日本語。テスト名は日本語の文（Swift は `@Test("…")`、C# はメソッド名そのもの）。
- 名前は省略しない（`index` であって `i` ではない）。意味の分からない数値は名前付きの定数にし、出典をコメントに書く。
- Windows 版は `TreatWarningsAsErrors` と `AnalysisLevel=latest-recommended`。警告 1 つでビルドが失敗する。
- Windows 版のテストのパッケージは `packages.lock.json` で固定している。手元で restore して lock ファイルが変わったら、意図した変更かを確かめる（CI は食い違うと失敗する）。
- キー入力の監視や日本語入力の設定の書き換えは自動テストできない。アプリの動作を変えたら、CONTRIBUTING.md の「手動での動作確認」を行う（できない場合はそう伝える）。
- 必要なツール（Xcode、.NET SDK など）が無く、ビルドやテストを実行できなかった場合は、確認できていないことをそのまま伝える。
