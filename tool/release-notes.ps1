# Refresh only the shared table above the localized release notes.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$spec = Get-Content -LiteralPath (Join-Path $root 'pubspec.yaml')
$version = ($spec | Select-String '^version: ([^+]+)\+\d+$').Matches.Groups[1].Value
$repo = ($spec | Select-String '^repository: (https://github.com/\S+)$').Matches.Groups[1].Value
$path = Join-Path $root 'RELEASE_NOTES.md'
$notes = [IO.File]::ReadAllText($path)
$title = "# Vaultra $version"
if (!$version -or !$repo -or ($notes -split '\r?\n', 2)[0] -cne $title) {
    throw 'Check the version and repository in pubspec.yaml and the release notes title.'
}
$base = "$repo/releases/download/v$version"
$prefix = "Vaultra-$version"
$table = @(
    '## 下载 / Downloads'
    ''
    '| 文件 / File | 下载 / Download |'
    '| --- | --- |'
    "| Android | [APK]($base/$prefix-android.apk) |"
    "| Windows x64 安装版 / Installer | [EXE]($base/$prefix-windows-amd64-setup.exe) |"
    "| Windows x64 免安装版 / Portable | [ZIP]($base/$prefix-windows-amd64-portable.zip) |"
    "| 源码 / Source code | [ZIP]($base/$prefix-source.zip) |"
    "| 校验值 / Checksums | [SHA256SUMS.txt]($base/SHA256SUMS.txt) |"
    "| 更新清单 / Update manifest | [JSON]($base/vaultra-update.json) · [签名 / Signature]($base/vaultra-update.json.sig) |"
)
$newline = if ($notes.Contains("`r`n")) { "`r`n" } else { "`n" }
$body = $notes.Substring($title.Length).TrimStart("`r", "`n")
$body = $body -creplace '\A## 下载 / Downloads\r?\n(?:\r?\n|\|[^\r\n]*\r?\n)*', ''
$updated = @($title, '', ($table -join $newline), '', $body) -join $newline
if ($notes -cne $updated) {
    [IO.File]::WriteAllText($path, $updated, [Text.UTF8Encoding]::new($false))
}
