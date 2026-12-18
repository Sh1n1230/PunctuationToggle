# 導入・更新・アンインストール

[README](../README.md#inbox_tray-インストール) の手順を、もう少し詳しく説明します。

## macOS

### 置き場所

`PunctuationToggle.app` は、「アプリケーション」フォルダー（または `~/Applications`）に移してから起動してください。ほかの場所（「ダウンロード」フォルダーなど）から起動すると、移すように案内が出ます。ほかの場所のままだと、OS の仕組みにより、アクセシビリティの許可が起動するたびに外れたり、「ログイン時に起動」がうまく動かなかったりするためです。

### 「開発元を検証できません」と表示されたとき

配布しているアプリは Apple の公証を受けていないため、初めて起動するときに「開発元を検証できません」と表示されます（公証を受けていない理由は [SECURITY.md](../SECURITY.md#配布するファイルの署名) にあります）。[ダウンロードしたファイルを確かめた](#ダウンロードしたファイルの検証)うえで、システム設定の「プライバシーとセキュリティ」を開き、下の方に出る「このまま開く」を選んでください。

### アクセシビリティの許可

初めて起動すると、アクセシビリティの許可を求める画面が出ます。「システム設定を開く」を選び、「プライバシーとセキュリティ」→「アクセシビリティ」で PunctuationToggle をオンにしてください。

許可するまで、メニューバーには警告の記号（⚠︎）が出ます。許可すると、今の句読点（「、。」など）の表示に変わります。再起動は要りません。

<img src="images/macos-menubar-warning.png" width="56" alt="メニューバーに、警告の記号（⚠︎）が表示されている">

切り替えキーを、ほかのアプリに渡さずに受け取るため、この許可が要ります。許可を要らなくする方法も調べましたが、修飾キーの単独押しを今のまま判定できる方法が無かったため、今の方式にしています（[#340](https://github.com/Sh1n1230/PunctuationToggle/issues/340)）。

## Windows

### .NET デスクトップ ランタイム

Windows 版は、.NET のランタイムを含めずに配っています。[.NET 10 のダウンロードのページ](https://dotnet.microsoft.com/download/dotnet/10.0)の「.NET デスクトップ ランタイム」（英語の表記は .NET Desktop Runtime）から、PC に合うもの（x64 または Arm64）を入れてください。.NET 10 の SDK を入れている場合は、すでに入っています。`dotnet --list-runtimes` に `Microsoft.WindowsDesktop.App 10.` で始まる行があれば、入っています。

入れずに起動すると、.NET を入れるよう求めるダイアログが表示されます。

ランタイムを含めて配ると、その部分には .NET Library License がかかり、配布する人が Microsoft を補償する義務などを負うため、含めない形にしています（[#377](https://github.com/Sh1n1230/PunctuationToggle/issues/377)）。

### 置き場所

zip は、PunctuationToggle だけを入れるフォルダー（例: `%LOCALAPPDATA%\Programs\PunctuationToggle`）に展開してから起動してください。管理者の権限は要りません。

> [!IMPORTANT]
> 「ダウンロード」フォルダーやデスクトップなど、ほかのファイルが置かれる場所で、そのまま起動しないでください。Windows は、exe と同じフォルダーにある DLL を先に読み込みます。悪意のある DLL（`version.dll` など）が同じフォルダーにあると、キー入力を受け取る本アプリの権限で読み込まれてしまいます。「ログイン時に起動」も、起動した場所を登録します。

### SmartScreen の警告が出たとき

コード署名をしていないため、初めて起動するときに Microsoft Defender SmartScreen の警告が出ることがあります。[ダウンロードしたファイルを確かめた](#ダウンロードしたファイルの検証)うえで、「詳細情報」を押し、「実行」を選んでください。

## ダウンロードしたファイルの検証

本アプリはすべてのキー入力を受け取れる権限を使うので、起動する前に、ファイルが本リポジトリでビルドされたもので、途中で書き換えられていないかを確かめてください。v1.1.0 より後のリリースでは、GitHub Actions でビルドしたファイルに[来歴証明（artifact attestation）](https://docs.github.com/ja/actions/how-tos/secure-your-work/use-artifact-attestations/use-artifact-attestations)を付け、SHA-256 のチェックサムの一覧（`SHA256SUMS.txt`）も添付しています。

### GitHub CLI で来歴証明を確かめる

[GitHub CLI](https://cli.github.com/)（`gh`）を使える場合は、次のコマンドで確かめられます。`Verification succeeded!` と出れば、本リポジトリのワークフローでビルドされ、書き換えられていないファイルです。

`<バージョン>` には、`v` の付いたタグの名前が入ります（例: `PunctuationToggle-v1.4.0-macOS.zip`）。SBOM（`.cdx.json`）の添付と、`SHA256SUMS.txt` の来歴証明は、v1.4.0 からです。v1.3.0 までの版では、zip だけを確かめてください（SBOM と `SHA256SUMS.txt` のコマンドは失敗します）。

```sh
gh attestation verify PunctuationToggle-<バージョン>-macOS.zip --repo Sh1n1230/PunctuationToggle
gh attestation verify PunctuationToggle-<バージョン>-win-x64.zip --repo Sh1n1230/PunctuationToggle    # Arm 版は -win-arm64.zip
gh attestation verify PunctuationToggle-<バージョン>-win-x64.cdx.json --repo Sh1n1230/PunctuationToggle  # SBOM（macOS 版は -macOS.cdx.json）
gh attestation verify SHA256SUMS.txt --repo Sh1n1230/PunctuationToggle

# ダウンロードしたフォルダーのファイルをまとめて確かめる場合
for file in PunctuationToggle-* SHA256SUMS.txt; do gh attestation verify "$file" --repo Sh1n1230/PunctuationToggle; done
```

### チェックサムで確かめる

GitHub CLI を使わない場合は、ファイルの SHA-256 の値が、リリースに添付した `SHA256SUMS.txt` と一致するかを確かめます。ただし、一致しても分かるのは「手元のファイルが、手元の `SHA256SUMS.txt` と合っている」ことだけです。v1.4.0 からは `SHA256SUMS.txt` にも来歴証明を付けているので、別の端末で `SHA256SUMS.txt` 自体を確かめることもできます。

```sh
# macOS（ダウンロードしたフォルダーで実行）
shasum -a 256 -c SHA256SUMS.txt --ignore-missing
```

```powershell
# Windows（PowerShell）
$zip = 'PunctuationToggle-<バージョン>-win-x64.zip'  # Arm 版は 'PunctuationToggle-<バージョン>-win-arm64.zip'
$entries = @(Get-Content .\SHA256SUMS.txt | Where-Object {
    $parts = $_ -split '\s+', 2
    $parts.Count -eq 2 -and $parts[1] -eq $zip
})

if ($entries.Count -ne 1) {
    Write-Error "SHA256SUMS.txt に $zip のチェックサムが1件だけ見つかりません。このファイルは実行しないでください。"
} else {
    $expected = ($entries[0] -split '\s+', 2)[0]
    $actual = (Get-FileHash -LiteralPath ".\$zip" -Algorithm SHA256).Hash

    if ($actual -ieq $expected) {
        '一致しました'
    } else {
        Write-Error '一致しません。このファイルは実行しないでください。'
    }
}
```

### SBOM（アプリに含まれるものの一覧）

v1.4.0 からのリリースには、アプリに含まれるものの一覧（SBOM。CycloneDX 形式の `PunctuationToggle-<バージョン>-win-x64.cdx.json` など）を添付しています。Windows 版は、exe に含まれるものの一覧です（v1.4.0 は exe に .NET ランタイムを含めていたので、その版の一覧です。次の版からはランタイムを含めないので、.NET の脆弱性の影響は、入れた .NET デスクトップ ランタイムの版で確かめてください）。macOS 版にも同じ形式の SBOM（`PunctuationToggle-<バージョン>-macOS.cdx.json`）を添付しています（macOS 版は OS のフレームワークだけを使っているので、外部のライブラリは含みません）。SBOM にも来歴証明を付けています。

## 新しい版の確認

本アプリは、更新を確かめるための通信をしません。キー入力を受け取り続けるアプリが裏で外と通信しないようにして、安全だと言える理由を単純に保つためです。

新しい版があるかは、メニューの「最新版を確認…」で確かめてください。ブラウザーで[最新のリリースのページ](https://github.com/Sh1n1230/PunctuationToggle/releases/latest)が開きます。「PunctuationToggle について」（Windows は「バージョン情報」）に出る版と比べ、新しい版があれば、ダウンロードして置き換えてください。

本アプリは日本語入力の公開されていない設定を使っているので、OS を更新して動かなくなったときも、新しい版で直っていることがあります。

## アンインストール

メニューの「ログイン時に起動」をオフにしてからアプリを終了し、次の手順でファイルを消します。どちらの OS でも、日本語入力の句読点は、最後に切り替えたままになります（戻し方は[使い方](usage.md#os-の設定画面で句読点を変える)にあります）。

### macOS

`PunctuationToggle.app` をゴミ箱に入れます。アクセシビリティの許可と、本アプリの設定も消したいときは、ターミナルで次を実行してください。

```sh
tccutil reset Accessibility io.github.sh1n1230.PunctuationToggle
defaults delete io.github.sh1n1230.PunctuationToggle
```

### Windows

展開したフォルダーを消します。「ログイン時に起動」の登録と、本アプリの設定も消したいときは、PowerShell で次を実行してください。

```powershell
Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'PunctuationToggle' -ErrorAction SilentlyContinue
Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run' -Name 'PunctuationToggle' -ErrorAction SilentlyContinue
Remove-Item -Path 'HKCU:\Software\PunctuationToggle' -Recurse -ErrorAction SilentlyContinue
```
