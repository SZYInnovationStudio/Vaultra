# Optional offline backup. This script never prints passwords or key material.
# Run interactively in PowerShell 7.4+. Keep the passphrase separate from the file.
param(
    [Parameter(Mandatory)][ValidateSet('Export','Restore')][string]$Action,
    [Parameter(Mandatory)][string]$File,
    [string]$Directory = "$env:LOCALAPPDATA\SZYInnovationStudio\VaultraKeys"
)
$ErrorActionPreference='Stop'
$project=[IO.Path]::GetFullPath((Split-Path $PSScriptRoot))
$store=[IO.Path]::GetFullPath($Directory)
$backup=[IO.Path]::GetFullPath($File)
foreach($path in $backup,$store){
    if($path -eq $project -or $path.StartsWith("$project\",[StringComparison]::OrdinalIgnoreCase)){
        throw 'Use a private location outside the project.'
    }
}
if ($Action -eq 'Export' -and (Test-Path -LiteralPath $backup)){throw 'Refusing to replace an existing backup'}
if ($Action -eq 'Restore' -and (Test-Path -LiteralPath $store)){throw 'Restore requires a new key directory'}
$names='vaultra-android.p12','vaultra-update.pem','android.cer','update-public.pem'
function Read-BackupKey([byte[]]$Salt) {
    $pass=Read-Host 'Offline backup passphrase (at least 16 characters)' -AsSecureString
    if ($pass.Length -lt 16) {throw 'Passphrase is too short'}
    $plain=[Net.NetworkCredential]::new('', $pass).Password
    try {
        return ,([Security.Cryptography.Rfc2898DeriveBytes]::Pbkdf2(
            $plain, $Salt, 1000000, [Security.Cryptography.HashAlgorithmName]::SHA256, 32))
    } finally { $plain=$null; $pass.Dispose() }
}
$magic=[Text.Encoding]::ASCII.GetBytes('VaultraKeys1')
try{
    if($Action -eq 'Export'){
        $salt=[Security.Cryptography.RandomNumberGenerator]::GetBytes(16)
        $nonce=[Security.Cryptography.RandomNumberGenerator]::GetBytes(12)
        $tag=[byte[]]::new(16)
        $material=@{}
        foreach($name in $names){$material[$name]=[Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $store $name)))}
        $protected=[IO.File]::ReadAllBytes((Join-Path $store 'passwords.dpapi'))
        $material.secrets=[Convert]::ToBase64String([Security.Cryptography.ProtectedData]::Unprotect($protected,$null,'CurrentUser'))
        $plainBytes=[Text.Encoding]::UTF8.GetBytes(($material | ConvertTo-Json -Compress))
        $cipher=[byte[]]::new($plainBytes.Length)
        $key=Read-BackupKey $salt
        $confirm=Read-BackupKey $salt
        if(![Security.Cryptography.CryptographicOperations]::FixedTimeEquals($key,$confirm)){throw 'Passphrases differ'}
        $aes=[Security.Cryptography.AesGcm]::new($key,16)
        $aes.Encrypt($nonce,$plainBytes,$cipher,$tag,$magic)
        $stream=[IO.File]::Open($backup,'CreateNew','Write','None')
        try {foreach($block in ($magic,$salt,$nonce,$tag,$cipher)){ $stream.Write($block,0,$block.Length) }}finally{$stream.Dispose()}
        'Encrypted backup written. Verify a restore to a new protected directory before moving devices.'
    }else{
        $inputFile=Get-Item -LiteralPath $backup
        if($inputFile.Length -gt 1MB -or $inputFile.Length -lt 57){throw 'Invalid backup'}
        $all=[IO.File]::ReadAllBytes($backup)
        if([Text.Encoding]::ASCII.GetString($all,0,12) -cne 'VaultraKeys1'){throw 'Unknown format'}
        $key=Read-BackupKey $all[12..27]
        $aes=[Security.Cryptography.AesGcm]::new($key,16)
        $plainBytes=[byte[]]::new($all.Length-56)
        $aes.Decrypt([byte[]]$all[28..39],[byte[]]$all[56..($all.Length-1)],[byte[]]$all[40..55],$plainBytes,$magic)
        $material=[Text.Encoding]::UTF8.GetString($plainBytes)|ConvertFrom-Json -AsHashtable
        $protected=[Security.Cryptography.ProtectedData]::Protect([Convert]::FromBase64String($material.secrets),$null,'CurrentUser')
        [void][IO.Directory]::CreateDirectory($store)
        $acl=Get-Acl -LiteralPath $store
        $acl.SetAccessRuleProtection($true,$false)
        $sid=[Security.Principal.WindowsIdentity]::GetCurrent().User
        $acl.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new($sid,'FullControl','ContainerInherit,ObjectInherit','None','Allow'))
        Set-Acl -LiteralPath $store -AclObject $acl
        foreach($name in $names){[IO.File]::WriteAllBytes((Join-Path $store $name),[Convert]::FromBase64String($material[$name]))}
        [IO.File]::WriteAllBytes((Join-Path $store 'passwords.dpapi'),$protected)
        'Restored to a new protected key directory.'
    }
}finally{
    if($aes){$aes.Dispose()}
    foreach($b in ($plainBytes,$key,$confirm)){if($b){[Array]::Clear($b,0,$b.Length)}}
    $material=$null
}
