$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
Install-ChocolateyZipPackage -PackageName 'kodinncli' `
  -Url64bit 'https://www.digitalsolutions.it/downloads/kodinncli/0.9.8/KodinnCli-0.9.8-win-x64.zip' `
  -Checksum64 'b7e3dea23dc47cd49280f1380b51effee18a7eafe641ddb35e7ed2b16ef2243a' -ChecksumType64 'sha256' `
  -UnzipLocation $toolsDir
# Chocolatey shims every .exe under tools (KodinnCli); `kodinn` is the short command.
Install-BinFile -Name 'kodinn' -Path (Join-Path $toolsDir 'KodinnCli-0.9.8-win-x64\KodinnCli.exe')
