# Local packaging only. No remote, tag or publishing operations.
param(
    [string]$Compiler = "$env:LOCALAPPDATA\VaultraDev\InnoSetup\ISCC.exe",
    [string]$KeyDirectory = "$env:LOCALAPPDATA\SZYInnovationStudio\VaultraKeys"
)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath (Split-Path $PSScriptRoot)
& "$PSScriptRoot/release-notes.ps1"
$versionMatch = (Select-String -Path pubspec.yaml -Pattern '^version: ([^\+]+)\+([0-9]+)').Matches
$version = $versionMatch.Groups[1].Value
$build = $versionMatch.Groups[2].Value
$prefix = "Vaultra-$version"
$dest = Join-Path $PWD "dist\v$version"
[void][IO.Directory]::CreateDirectory($dest)
$release = (Resolve-Path 'build/windows/x64/runner/Release').Path
$win = Get-Item -LiteralPath "$release\vaultra.exe"
if ($win.VersionInfo.FileVersion -ne "$version+$build") { throw 'Wrong Windows version' }
foreach ($item in 'data\app.so','flutter_windows.dll','sqlite3.dll','libsodium.dll','local_auth_windows_plugin.dll') {
    if (!(Test-Path -LiteralPath "$release\$item")) {throw "Missing $item"}
}
# Flutter tests can leave a native asset map containing absolute development
# paths in the shared output. Use the map belonging to the exact Windows AOT.
$appHash = (Get-FileHash -LiteralPath "$release\data\app.so").Hash
$nativeMap = Get-ChildItem -Path '.dart_tool/flutter_build/*/native_assets.json' -File |
    Where-Object {
        $app = Join-Path $_.Directory.FullName 'app.so'
        (Test-Path -LiteralPath $app) -and (Get-FileHash -LiteralPath $app).Hash -eq $appHash
    } | Select-Object -First 1
if (!$nativeMap) {throw 'No native assets map matching the Windows build'}
$nativeLibraries = (Get-Content -LiteralPath $nativeMap.FullName -Raw | ConvertFrom-Json).'native-assets'.windows_x64
if ($nativeLibraries.'package:sodium/libsodium'[1] -ne 'libsodium.dll' -or
    $nativeLibraries.'package:sqlite3/src/ffi/libsqlite3.g.dart'[1] -ne 'sqlite3.dll') {
    throw 'Unexpected Windows library paths'
}
Copy-Item -LiteralPath $nativeMap.FullName -Destination "$release\native_assets.json" -Force
$tools = Join-Path $env:ANDROID_HOME 'build-tools\36.0.0'
$apk = 'build\app\outputs\flutter-apk\app-release.apk'
$badging = & "$tools\aapt.exe" dump badging $apk
if ($LASTEXITCODE -or !$badging[0].Contains("name='cn.szystudio.vaultra' versionCode='$build' versionName='$version'")) {throw 'Wrong APK version'}
$sign = & "$tools\apksigner.bat" verify --print-certs $apk
$expected = (Get-FileHash -LiteralPath "$KeyDirectory\android.cer").Hash
if ($LASTEXITCODE -or ($sign -match 'Android Debug') -or !($sign -match "certificate SHA-256 digest: $expected$")) {throw 'Android certificate mismatch'}
Copy-Item -LiteralPath $apk -Destination "$dest\$prefix-android.apk"
$pub = [Convert]::FromBase64String(([IO.File]::ReadAllLines("$KeyDirectory\update-public.pem") | Where-Object {$_ -notmatch '^-'}) -join '')
if (!(Get-Content lib/data/update_service.dart -Raw).Contains([Convert]::ToBase64String($pub[-32..-1]))) {throw 'Update key mismatch'}
$installer = "$prefix-windows-amd64-setup.exe"
& $Compiler /Q "/O$dest" "/DVersion=$version" 'windows\vaultra.iss'
if ($LASTEXITCODE -or !(Test-Path -LiteralPath "$dest\$installer")) {throw 'Inno Setup failed'}

function Write-VaultraZip([string]$filename, [System.Collections.IDictionary]$members) {
    $staging = Join-Path $dest ([guid]::NewGuid().ToString('N') + '.tmp')
    $zip = [IO.Compression.ZipFile]::Open($staging,'Create')
    try {
        foreach ($n in $members.Keys) {
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,$members[$n],$n)
        }
    } finally { $zip.Dispose() }
    $zip = [IO.Compression.ZipFile]::OpenRead($staging)
    try {
        foreach ($member in $zip.Entries) {
            $stream=$member.Open()
            try {
                if((Get-FileHash -InputStream $stream).Hash -ne (Get-FileHash -LiteralPath $members[$member.FullName]).Hash) {throw "ZIP mismatch $($member.FullName)"}
            } finally { $stream.Dispose() }
        }
    } finally { $zip.Dispose() }
    [IO.File]::Move($staging,(Join-Path $dest $filename),$true)
    "$filename verified $($members.Count) files"
}

$portable=[ordered]@{}
foreach ($file in Get-ChildItem -LiteralPath $release -Recurse -File) {
    $relative=[IO.Path]::GetRelativePath($release,$file.FullName).Replace('\','/')
    if ($relative -match 'installed\.marker|unins\d+\.exe') {throw 'Installation files in portable build'}
    $portable[$relative]=$file.FullName
}
foreach ($name in 'README.md','README.en.md','RELEASE_NOTES.md','docs/external-import.md','docs/windows-desktop.md','pubspec.lock','LICENSE','THIRD_PARTY_NOTICES.txt') {
    $portable[$name]=(Resolve-Path -LiteralPath $name).Path
}
Write-VaultraZip "$prefix-windows-amd64-portable.zip" $portable

$names = git -c core.quotepath=false ls-files --cached --others --exclude-standard
if ($LASTEXITCODE -or !$names -or $names -match '(^|/)(build|dist|\.gradle|\.dart_tool|\.kotlin|\.idea|\.git)/|(^|/)(key|local)\.properties$|\.(p12|pfx|key|pem|dpapi|jks|keystore|db|vaultra|env)$') {throw 'Unsafe source archive'}
$sources=[ordered]@{}
foreach ($name in $names) {
    $file=Get-Item -LiteralPath $name -Force
    if ($file.LinkType) {throw 'Unexpected link in source files'}
    $sources["Vaultra/$name"]=$file.FullName
}
Write-VaultraZip "$prefix-source.zip" $sources
& "$PSScriptRoot\signing.ps1" -Action SignUpdates -Directory $KeyDirectory -BundleDir $dest
$lines=foreach ($filename in "$prefix-android.apk",$installer,"$prefix-windows-amd64-portable.zip","$prefix-source.zip",'vaultra-update.json','vaultra-update.json.sig') {
    "$((Get-FileHash -LiteralPath "$dest\$filename").Hash.ToLowerInvariant())  $filename"
}
[IO.File]::WriteAllText("$dest\SHA256SUMS.txt",($lines -join [char]10)+[char]10,[Text.Encoding]::ASCII)
"Ready in $dest"
