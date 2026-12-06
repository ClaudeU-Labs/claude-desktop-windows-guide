# Requires Windows PowerShell 5.1 or PowerShell 7 on Windows.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$LiteralPath,
    [ValidateNotNullOrEmpty()]
    [string]$ExpectedPublisher = 'Anthropic, PBC',
    [ValidatePattern('^[a-fA-F0-9]{64}$')]
    [string]$ExpectedSha256,
    [switch]$AsJson
)

$ErrorActionPreference = 'Stop'
foreach ($moduleName in 'Microsoft.PowerShell.Security', 'Microsoft.PowerShell.Utility') {
    Import-Module (Join-Path $PSHOME "Modules\$moduleName\$moduleName.psd1") -ErrorAction Stop
}

function Read-InstallerManifest {
    param([string]$Path)

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    try {
        $archive = [IO.Compression.ZipFile]::OpenRead($Path)
    } catch [IO.InvalidDataException] {
        return @{ Status = 'InvalidArchive' }
    }
    try {
        $entry = $archive.GetEntry('AppxManifest.xml')
        if ($null -eq $entry) { return @{ Status = 'MissingManifest' } }
        if ($entry.Length -gt 524288) { return @{ Status = 'ManifestTooLarge' } }
        $settings = [Xml.XmlReaderSettings]::new()
        $settings.DtdProcessing = [Xml.DtdProcessing]::Prohibit
        $settings.XmlResolver = $null
        $settings.MaxCharactersInDocument = 524288
        $stream = $entry.Open()
        try {
            $reader = [Xml.XmlReader]::Create($stream, $settings)
            try {
                $manifest = [Xml.XmlDocument]::new()
                $manifest.XmlResolver = $null
                $manifest.Load($reader)
                $identity = $manifest.SelectSingleNode("/*[local-name()='Package']/*[local-name()='Identity']")
                if ($null -eq $identity) { return @{ Status = 'MissingIdentity' } }
                return @{
                    Status = 'Read'
                    Name = $identity.GetAttribute('Name')
                    Version = $identity.GetAttribute('Version')
                    Architecture = $identity.GetAttribute('ProcessorArchitecture')
                    Publisher = $identity.GetAttribute('Publisher')
                }
            } finally {
                $reader.Dispose()
            }
        } catch [Xml.XmlException] {
            return @{ Status = 'InvalidManifest' }
        } catch [IO.InvalidDataException] {
            return @{ Status = 'InvalidManifest' }
        } finally {
            $stream.Dispose()
        }
    } finally {
        $archive.Dispose()
    }
}

$file = Get-Item -LiteralPath $LiteralPath
if ($file -isnot [IO.FileInfo] -or $file.Extension -notin '.exe', '.msix', '.appx') {
    throw 'Choose one local .exe, .msix, or .appx file.'
}

# Reuse the same read-only file while collecting evidence. Never launch the target.
$lock = [IO.File]::Open($file.FullName, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::Read)
try {
    $signature = Get-AuthenticodeSignature -LiteralPath $file.FullName
    $hash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
    $size = $lock.Length
    $metadata = @{ Status = 'NotApplicable' }
    if ($file.Extension -in '.msix', '.appx') {
        $metadata = Read-InstallerManifest -Path $file.FullName
    }
} finally {
    $lock.Dispose()
}

$publisher = $null
if ($signature.SignerCertificate) {
    $publisher = $signature.SignerCertificate.GetNameInfo(
        [Security.Cryptography.X509Certificates.X509NameType]::SimpleName, $false
    )
}
$hashMatches = $null
if ($ExpectedSha256) { $hashMatches = $hash -ieq $ExpectedSha256 }
$osArchitecture = $null
if ('System.Runtime.InteropServices.RuntimeInformation' -as [type]) {
    $osArchitecture = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()
}
$report = [pscustomobject][ordered]@{
    FileName = $file.Name
    Bytes = $size
    Sha256 = $hash
    SignatureStatus = $signature.Status.ToString()
    Signer = $publisher
    ExpectedSigner = $ExpectedPublisher
    SignatureAndSignerMatch = ($signature.Status -eq 'Valid' -and $publisher -ceq $ExpectedPublisher)
    HashMatchesReference = $hashMatches
    OsArchitecture = $osArchitecture
    ManifestStatus = $metadata.Status
    ManifestPackageName = $metadata.Name
    ManifestVersion = $metadata.Version
    ManifestArchitectureDeclared = $metadata.Architecture
    ManifestPublisherDeclared = $metadata.Publisher
}

if ($AsJson) { $report | ConvertTo-Json -Depth 3 } else { $report }
