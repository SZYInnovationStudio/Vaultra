# PowerShell 7 on Windows. All private material lives outside the source tree.
param(
    [Parameter(Mandatory)][ValidateSet('Init','Android','SignUpdates','VerifyUpdates','PublicKeys')]
    [string]$Action,
    [string]$Directory = "$env:LOCALAPPDATA\SZYInnovationStudio\VaultraKeys",
    [string]$BundleDir = 'dist'
)
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath (Split-Path $PSScriptRoot)
$dir = [IO.Path]::GetFullPath($Directory)
if ($dir.StartsWith("$PWD\", [StringComparison]::OrdinalIgnoreCase) -or $dir -eq $PWD.Path) {
    throw 'Keys must be outside this project.'
}
$android = Join-Path $dir 'vaultra-android.p12'
$updates = Join-Path $dir 'vaultra-update.pem'
$pub = Join-Path $dir 'update-public.pem'
$protected = Join-Path $dir 'passwords.dpapi'
$versionLine = (Select-String -Path pubspec.yaml -Pattern '^version: ([^\+]+)\+([0-9]+)').Matches
$version = $versionLine.Groups[1].Value
$build = [int]$versionLine.Groups[2].Value
function Assert-Exit { if ($LASTEXITCODE -ne 0) { throw "Tool failed with code $LASTEXITCODE." } }
if ($Action -eq 'Init') {
    if (Test-Path -LiteralPath $dir) { throw 'Key directory exists. Refusing to replace existing signing keys.' }
    [void](Get-Command openssl,keytool)
    [void][IO.Directory]::CreateDirectory($dir)
    $acl = Get-Acl -LiteralPath $dir
    $acl.SetAccessRuleProtection($true,$false)
    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User
    $acl.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new($sid,'FullControl','ContainerInherit,ObjectInherit','None','Allow'))
    Set-Acl -LiteralPath $dir -AclObject $acl
    $bytes = [Security.Cryptography.RandomNumberGenerator]::GetBytes(64)
    $encrypted = [Security.Cryptography.ProtectedData]::Protect($bytes,$null,'CurrentUser')
    [IO.File]::WriteAllBytes($protected,$encrypted)
}
try {
    if ($Action -in 'Init','Android','SignUpdates') {
        $bytes = [Security.Cryptography.ProtectedData]::Unprotect([IO.File]::ReadAllBytes($protected),$null,'CurrentUser')
        if ($Action -in 'Init','Android') {
            $env:VAULTRA_STORE_FILE = $android
            $env:VAULTRA_STORE_PASSWORD = [Convert]::ToHexString($bytes[0..31])
        }
        if ($Action -in 'Init','SignUpdates') { $env:VAULTRA_UPDATE_PASSWORD = [Convert]::ToHexString($bytes[32..63]) }
        [Array]::Clear($bytes,0,$bytes.Length)
    }
    if ($Action -eq 'Init') {
        keytool -genkeypair -storetype PKCS12 -keystore "$android" -storepass:env VAULTRA_STORE_PASSWORD -alias vaultra -keyalg RSA -keysize 4096 -sigalg SHA256withRSA -validity 14610 -dname 'CN=Vaultra, O=SZY Innovation Studio, C=CN' -noprompt
        Assert-Exit
        keytool -exportcert -keystore "$android" -storepass:env VAULTRA_STORE_PASSWORD -alias vaultra -file (Join-Path $dir 'android.cer')
        Assert-Exit
        openssl genpkey -algorithm ED25519 -aes-256-cbc -pass env:VAULTRA_UPDATE_PASSWORD -out "$updates"
        Assert-Exit
        openssl pkey -in "$updates" -passin env:VAULTRA_UPDATE_PASSWORD -pubout -out "$pub"
        Assert-Exit
    }
    if ($Action -in 'PublicKeys','Init') {
        $der = [Convert]::FromBase64String(([IO.File]::ReadAllLines($pub) | Where-Object {$_ -notmatch '^-'}) -join '')
        if ($der.Length -ne 44) {throw 'Invalid public key'}
        'Update public key ' + [Convert]::ToBase64String($der[-32..-1])
        'Android certificate SHA256 ' + (Get-FileHash -LiteralPath (Join-Path $dir 'android.cer')).Hash
    }
    if ($Action -eq 'Android') {
        if (!(Test-Path -LiteralPath $android)) {throw 'Missing Android keystore'}
        flutter --no-version-check build apk --release --no-pub
        Assert-Exit
        $apksigner = Join-Path $env:ANDROID_HOME 'build-tools\36.0.0\apksigner.bat'
        $cert = & $apksigner verify --print-certs 'build\app\outputs\flutter-apk\app-release.apk'
        Assert-Exit
        $expected = (Get-FileHash -LiteralPath (Join-Path $dir 'android.cer')).Hash
        if (!($cert -match "certificate SHA-256 digest: $expected$")) {throw 'Unexpected Android certificate'}
        'Android signing certificate verified.'
    }
    if ($Action -in 'SignUpdates','VerifyUpdates') {
        $manifest = Join-Path $BundleDir 'vaultra-update.json'
        $sig = "$manifest.sig"
        if ($Action -eq 'SignUpdates') {
            $assets = foreach ($suffix in 'android.apk','windows-amd64-setup.exe','windows-amd64-portable.zip') {
                $name = "Vaultra-$version-$suffix"
                $file = Get-Item -LiteralPath (Join-Path $BundleDir $name)
                [ordered]@{ name=$name; size=$file.Length; sha256=(Get-FileHash $file.FullName).Hash.ToLowerInvariant() }
            }
            $json = [ordered]@{ tag="v$version"; build=$build; assets=@($assets) } | ConvertTo-Json -Depth 5 -Compress
            [IO.File]::WriteAllText([IO.Path]::GetFullPath($manifest),$json,[Text.UTF8Encoding]::new($false))
            openssl pkeyutl -sign -rawin -in "$manifest" -inkey "$updates" -passin env:VAULTRA_UPDATE_PASSWORD -out "$sig"
            Assert-Exit
        }
        openssl pkeyutl -verify -rawin -in "$manifest" -inkey "$pub" -pubin -sigfile "$sig"
        Assert-Exit
    }
} finally {
    Remove-Item Env:VAULTRA_STORE_FILE,Env:VAULTRA_STORE_PASSWORD,Env:VAULTRA_UPDATE_PASSWORD -ErrorAction SilentlyContinue
}
