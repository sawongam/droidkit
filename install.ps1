# Installs the droidkit standalone binary on Windows.
#
#   irm https://raw.githubusercontent.com/sawongam/droidkit/master/install.ps1 | iex
#
# Options (environment variables):
#   DROIDKIT_VERSION      version to install, e.g. 1.0.1 (default: latest)
#   DROIDKIT_INSTALL_DIR  where to put the binary (default: %LOCALAPPDATA%\droidkit\bin)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$repo = 'sawongam/droidkit'
$version = if ($env:DROIDKIT_VERSION) { $env:DROIDKIT_VERSION } else { 'latest' }
$installDir = if ($env:DROIDKIT_INSTALL_DIR) { $env:DROIDKIT_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA 'droidkit\bin' }

if (-not [Environment]::Is64BitOperatingSystem) { throw 'droidkit needs 64-bit Windows.' }
$target = 'droidkit-windows-x64'
$base = if ($version -eq 'latest') {
  "https://github.com/$repo/releases/latest/download"
} else {
  "https://github.com/$repo/releases/download/v$($version.TrimStart('v'))"
}

$tmp = Join-Path ([IO.Path]::GetTempPath()) ([Guid]::NewGuid())
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
  Write-Host "Downloading $target ($version)..."
  $zip = Join-Path $tmp "$target.zip"
  Invoke-WebRequest -UseBasicParsing "$base/$target.zip" -OutFile $zip
  $sums = (Invoke-WebRequest -UseBasicParsing "$base/SHA256SUMS").Content
  if ($sums -is [byte[]]) { $sums = [Text.Encoding]::UTF8.GetString($sums) }

  $line = ($sums -split "`n") | Where-Object { $_ -match " $target\.zip\s*$" } | Select-Object -First 1
  if (-not $line) { throw "No checksum for $target.zip" }
  $expected = ($line -split '\s+')[0]
  $actual = (Get-FileHash -Algorithm SHA256 $zip).Hash
  if ($actual -ne $expected) { throw 'Checksum mismatch.' }

  Expand-Archive -Path $zip -DestinationPath $tmp -Force
  New-Item -ItemType Directory -Force -Path $installDir | Out-Null
  Copy-Item (Join-Path $tmp 'droidkit.exe') (Join-Path $installDir 'droidkit.exe') -Force
} finally {
  Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}

$exe = Join-Path $installDir 'droidkit.exe'
Write-Host "Installed $(& $exe --version) to $exe"

$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not (($userPath -split ';') -contains $installDir)) {
  [Environment]::SetEnvironmentVariable('Path', ($installDir + ';' + $userPath).TrimEnd(';'), 'User')
  Write-Host "Added $installDir to your user PATH. Open a new terminal, then run: droidkit setup"
} else {
  Write-Host 'Run: droidkit setup'
}
