# PunctuationToggle（Windows 版）を終了して削除し、「ログイン時に起動」の登録と設定を消す。
# Windows の「スタートアップ アプリ」で自動起動を無効にした記録（StartupApproved\Run の PunctuationToggle）も消す。
# 残すと、入れ直して「ログイン時に起動」をオンにしても、残った記録のために自動起動しないため（#348）。
# Microsoft IME の句読点の設定は、最後に切り替えた状態のまま残る。
# 使い方: powershell -ExecutionPolicy Bypass -File .\Windows\uninstall.ps1
$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'InstallCommon.ps1')

Stop-InstalledApp

# 値やキーがあるときだけ削除し、消せなければ場所を示して中止する（消せなかったのに「アンインストールしました」と表示しない）
$runKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$startupApprovedKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
$settingsKey = 'HKCU:\Software\PunctuationToggle'
try {
    foreach ($key in @($runKey, $startupApprovedKey)) {
        if ($null -ne (Get-ItemProperty -Path $key -Name 'PunctuationToggle' -ErrorAction SilentlyContinue)) {
            Remove-ItemProperty -Path $key -Name 'PunctuationToggle'
        }
    }
    if (Test-Path -Path $settingsKey) {
        Remove-Item -Path $settingsKey -Recurse
    }
}
catch {
    throw "「ログイン時に起動」の登録（$runKey と $startupApprovedKey の PunctuationToggle）か設定（$settingsKey）を削除できませんでした。もう一度実行するか、レジストリ エディターで削除してください。`n$($_.Exception.Message)"
}

$wasInstalled = Test-Path -LiteralPath $destination
Remove-InstalledFolder

if ($wasInstalled) {
    Write-Host "アンインストールしました: $destination"
}
else {
    Write-Host "$destination にアプリはありませんでした。「ログイン時に起動」の登録と設定だけを削除しました。"
}
