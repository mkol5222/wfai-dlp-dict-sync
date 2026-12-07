# Install dlp-dict-sync from the latest GitHub release with SHA-256 verification.
# Usage:
#   irm https://raw.githubusercontent.com/mkol5222/wfai-dlp-dict-sync/main/install.ps1 | iex
# Override install dir:
#   $env:INSTALL_DIR = "C:\tools\dlp-dict-sync"; irm https://raw.githubusercontent.com/mkol5222/wfai-dlp-dict-sync/main/install.ps1 | iex

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Repo = "mkol5222/wfai-dlp-dict-sync"
$Bin = "dlp-dict-sync"
$BaseUrl = "https://github.com/$Repo/releases/latest/download"
$InstallDir = if ($env:INSTALL_DIR) { $env:INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA $Bin }

$ArchRaw = $null
try {
    $ArchRaw = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString()
} catch {
    $ArchRaw = $env:PROCESSOR_ARCHITECTURE
}

switch ($ArchRaw.ToUpperInvariant()) {
    "X64"   { $Arch = "amd64" }
    "AMD64" { $Arch = "amd64" }
    "ARM64" { $Arch = "arm64" }
    default { throw "Unsupported Windows architecture: $ArchRaw" }
}

$Asset = "$Bin-windows-$Arch.exe"
$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("$Bin-install-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $Tmp -Force | Out-Null

try {
    $BinPath = Join-Path $Tmp $Asset
    $SumsPath = Join-Path $Tmp "SHA256SUMS"

    Write-Host "Downloading $Asset from $Repo (latest release)..."
    Invoke-WebRequest -Uri "$BaseUrl/$Asset" -OutFile $BinPath -UseBasicParsing
    Invoke-WebRequest -Uri "$BaseUrl/SHA256SUMS" -OutFile $SumsPath -UseBasicParsing

    $Expected = $null
    foreach ($Line in Get-Content -Path $SumsPath) {
        if ($Line -match '^\s*([0-9a-fA-F]{64})\s+\*?(.+?)\s*$') {
            if ($Matches[2] -eq $Asset) {
                $Expected = $Matches[1].ToLowerInvariant()
                break
            }
        }
    }
    if (-not $Expected) {
        throw "$Asset not found in SHA256SUMS"
    }

    $Actual = (Get-FileHash -Path $BinPath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($Actual -ne $Expected) {
        throw "Checksum mismatch for $Asset (expected $Expected, got $Actual)"
    }
    Write-Host "Verified SHA-256: $Actual"

    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    $Dest = Join-Path $InstallDir "$Bin.exe"
    Copy-Item -Path $BinPath -Destination $Dest -Force

    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
    $Entries = if ($UserPath) { $UserPath -split ';' | Where-Object { $_ -ne '' } } else { @() }
    $AlreadyInPath = $Entries | Where-Object { $_.TrimEnd('\') -ieq $InstallDir.TrimEnd('\') }
    if (-not $AlreadyInPath) {
        $NewUserPath = if ($UserPath) { "$UserPath;$InstallDir" } else { $InstallDir }
        [Environment]::SetEnvironmentVariable("Path", $NewUserPath, "User")
        Write-Host "Added $InstallDir to your user PATH (open a new terminal if needed)."
    }
    if (($env:Path -split ';') -notcontains $InstallDir) {
        $env:Path = "$InstallDir;$env:Path"
    }

    Write-Host "Installed $Dest"
    & $Dest --version
} finally {
    Remove-Item -Path $Tmp -Recurse -Force -ErrorAction SilentlyContinue
}
