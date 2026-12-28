# :arrows_counterclockwise: PunctuationToggle

[![CI](https://github.com/Sh1n1230/PunctuationToggle/actions/workflows/ci.yml/badge.svg)](https://github.com/Sh1n1230/PunctuationToggle/actions/workflows/ci.yml)

[最新のリリース](https://github.com/Sh1n1230/PunctuationToggle/releases/latest) ・ ライセンス: [MIT](LICENSE)

論文やレポートの「，．」と、ふだんの文章の「、。」を、好きなキー1つで切り替える常駐アプリです。macOS でも Windows でも、同じように使えます。

| 「、。」のとき | 「，．」のとき |
|---|---|
| <img src="docs/images/macos-menubar-touten-kuten.png" width="56" alt="メニューバーに「、。」と表示されている"> | <img src="docs/images/macos-menubar-comma-period.png" width="56" alt="メニューバーに「，．」と表示されている"> |

画像は macOS のメニューバーです。Windows ではタスクトレイに同じように表示されます（[Windows の画像](docs/usage.md#windows-の表示とメニュー)）。

## :sparkles: 特長

- :key: 右 Command（Windows は右 Ctrl）を単独で押して離すだけで切り替わります。キーは変えられます。Command＋C などのショートカットは、今までどおり使えます。
- :pencil2: 入力した文字を後から置き換えるのではなく、日本語入力の句読点の設定そのものを変えます。そのため、ターミナルやコードエディターを含め、どのアプリでも同じように使えます。
- :lock: アプリは、更新の確認を含め、自動で外部と通信しません（確かめ方は[脅威モデル](docs/THREAT_MODEL.md)にあります）。

句読点は OS の設定画面でも変えられますが、変えるたびにいくつもの画面を開く必要があります（[場所](docs/usage.md#os-の設定画面で句読点を変える)）。Karabiner-Elements の設定を書いたり、OS ごとに別の切り替えツールを入れたりする方法もあります。本アプリは、その手間なしに、どちらの OS でも同じキー操作で切り替えられます。

| | macOS | Windows |
|---|---|---|
| 動く環境 | macOS 26 以降 | Windows 11（Windows 10 でも動く見込みですが、確かめていません）と [.NET 10 デスクトップ ランタイム](https://dotnet.microsoft.com/download/dotnet/10.0) |
| 対象の日本語入力 | macOS の日本語入力 | Microsoft IME |
| 初めの切り替えキー | 右 Command | 右 Ctrl |

## :inbox_tray: インストール

[Releases](https://github.com/Sh1n1230/PunctuationToggle/releases) からダウンロードして使います。リポジトリを取得（clone）したり、ビルドしたりする必要はありません。

> [!CAUTION]
> 本アプリは、すべてのキー入力を受け取れる権限を使います。必ず本リポジトリの Releases から入手し、[ダウンロードしたファイルを確かめて](docs/install.md#ダウンロードしたファイルの検証)から起動してください。

### macOS

1. `PunctuationToggle-<バージョン>-macOS.zip` をダウンロードし、[ファイルを確かめます](docs/install.md#ダウンロードしたファイルの検証)。
2. zip を展開し、`PunctuationToggle.app` を「アプリケーション」フォルダーに移して起動します。「開発元を検証できません」と出たときは、システム設定の「プライバシーとセキュリティ」で「このまま開く」を選びます（[詳しく](docs/install.md#開発元を検証できませんと表示されたとき)）。
3. アクセシビリティの許可を求められたら、「システム設定を開く」を選び、PunctuationToggle をオンにします。メニューバーの表示が ⚠︎ から「、。」に変われば準備完了です。

### Windows

1. [.NET 10 デスクトップ ランタイム](https://dotnet.microsoft.com/download/dotnet/10.0)を入れていない場合は、入れます（[詳しく](docs/install.md#net-デスクトップ-ランタイム)）。
2. `PunctuationToggle-<バージョン>-win-x64.zip`（Arm の場合は `win-arm64`）をダウンロードし、[ファイルを確かめます](docs/install.md#ダウンロードしたファイルの検証)。
3. PunctuationToggle だけを入れるフォルダー（例: `%LOCALAPPDATA%\Programs\PunctuationToggle`）に展開し、`PunctuationToggle.exe` を起動します。「ダウンロード」フォルダーでそのまま起動しないでください（[理由](docs/install.md#置き場所-1)）。
4. SmartScreen の警告が出たときは、「詳細情報」を押し、「実行」を選びます。

更新とアンインストールの方法は [docs/install.md](docs/install.md) にあります。

## :rocket: 使い方

切り替えキーを単独で押して離すと、「、。」と「，．」が切り替わります。今の句読点は、メニューバー・タスクトレイに表示されます。

メニューからも、句読点の切り替え、切り替えキーの変更、「ログイン時に起動」のオン・オフができます。Windows は、タスクトレイのアイコンを左クリックしても切り替わります。

<img src="docs/images/macos-menu.png" width="295" alt="macOS のメニュー。「，．」モード、切り替えキーを変更…、ログイン時に起動、アクセシビリティ設定を開く、最新版を確認…、PunctuationToggle について、終了が並んでいる">

Windows のメニューもほぼ同じ項目です（[Windows の画像](docs/usage.md#windows-の表示とメニュー)）。

切り替えキーは、メニューの「切り替えキーを変更…」で、使いたいキーを押すと変わります。選べるキーと注意は [docs/usage.md](docs/usage.md#切り替えキーの変更) にあります。

## :wrench: 困ったとき

| 起きていること | 確かめること |
|---|---|
| macOS で、メニューバーに ⚠︎ が出ている | アクセシビリティの許可（[詳しく](docs/troubleshooting.md#macos)） |
| 切り替えキーが効かない | パスワードの入力欄や、管理者の権限で動くウィンドウが前にないか（[詳しく](docs/troubleshooting.md#切り替えキーが効かない)） |
| 句読点が切り替わらない | 使っている日本語入力が、macOS の日本語入力か Microsoft IME か（[詳しく](docs/troubleshooting.md#句読点が切り替わらない)） |
| アプリを終了した後に句読点を戻したい | OS の設定画面で変える（[場所](docs/usage.md#os-の設定画面で句読点を変える)） |

解決しないときは、[Discussions の Q&A](https://github.com/Sh1n1230/PunctuationToggle/discussions/categories/q-a) で聞くか、[Issue](https://github.com/Sh1n1230/PunctuationToggle/issues) で知らせてください（[報告に書くこと](docs/troubleshooting.md#不具合の報告)）。脆弱性は Issue に書かず、[SECURITY.md](SECURITY.md) の手順で報告してください。

## :books: ドキュメント

| 文書 | 内容 |
|---|---|
| [導入・更新・アンインストール](docs/install.md) | 置き場所、警告が出たとき、ダウンロードしたファイルの検証、更新、アンインストール |
| [使い方](docs/usage.md) | 操作の一覧、Windows の表示とメニュー、切り替えキーの変更、OS の設定画面で句読点を変える方法 |
| [困ったとき](docs/troubleshooting.md) | 切り替えキーが効かないとき、アプリの制限、不具合の報告 |
| [動作の仕組み](docs/how-it-works.md) | 書き換える設定、動作を確認した OS 環境 |
| [脅威モデル](docs/THREAT_MODEL.md) | 守るもの、想定する攻撃と対策 |
| [変更履歴](CHANGELOG.md) | 版ごとの変更 |

## :computer: 開発と貢献

[@Sh1n1230](https://github.com/Sh1n1230) が管理しています。機能の提案や不具合の修正、文書の改善を歓迎します。ソースからのビルド、テスト、コーディング規約は [CONTRIBUTING.md](CONTRIBUTING.md) にあります。参加するときは[行動規範](CODE_OF_CONDUCT.md)を守ってください。

## :scroll: ライセンス

[MIT License](LICENSE)。外部の方から受け入れた変更の著作権表示は [NOTICE.md](NOTICE.md) にあります。

macOS は、米国およびその他の国で登録された Apple Inc. の商標です。Microsoft、Windows は、Microsoft グループの企業の商標です。
