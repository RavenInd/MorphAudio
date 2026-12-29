# SPDX-License-Identifier: MIT
# Stage unsigned developer artifacts. No installation, registry or trust changes.
[CmdletBinding()]
param([switch]$CheckWdk)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$build = Join-Path $root 'build'
$out = Join-Path $build 'preview'
if (Test-Path -LiteralPath $out) { throw 'build/preview already exists. Archive it or use a clean build tree.' }
$null = New-Item -ItemType Directory -Path $out
foreach ($name in 'MorphAudioSend.exe','MorphAudioCapture.dll') {
    $file = Get-Item -LiteralPath (Join-Path $build $name)
    $info = $file.VersionInfo
    if ($info.ProductName -cne 'MorphAudio' -or $info.OriginalFilename -cne $name -or
        $info.ProductVersion -ne '0.1.0.0' -or $info.FileVersion -ne '0.1.0.0') {
        throw "Unexpected version resource for $name"
    }
    Copy-Item -LiteralPath $file.FullName -Destination $out
}
foreach ($name in 'LICENSE','README.md','PRIVACY.md','SECURITY.md','docs','packaging') {
    Copy-Item -Recurse -LiteralPath (Join-Path $root $name) -Destination $out
}
if ($CheckWdk) {
    # Tools from the WDK must be on PATH. Keep non-installable inputs in the preview.
    foreach ($part in 'Capture','Extension') {
        $folder = Join-Path $build "wdk-$part"
        $null = New-Item -ItemType Directory -Path $folder
        $inf = Join-Path $folder "MorphAudio$part.inf"
        $text = [IO.File]::ReadAllText((Join-Path $root "packaging/MorphAudio$part.inx"))
        [IO.File]::WriteAllText($inf,($text -replace '\r?\n', "`r`n"),[Text.Encoding]::Unicode)
        if ($part -eq 'Capture') { Copy-Item "$out/MorphAudioCapture.dll" $folder }
        & infverif.exe /w $inf
        if ($LASTEXITCODE -ne 0) { throw "InfVerif failed for $part" }
        & Inf2Cat.exe "/driver:$folder" /os:10_25H2_X64 /nocat /verbose
        if ($LASTEXITCODE -ne 0) { throw "Inf2Cat preflight failed for $part" }
    }
}
$zip = Join-Path $build 'MorphAudio-0.1.0-windows-x64-unsigned.zip'
Compress-Archive -Path "$out/*" -DestinationPath $zip -CompressionLevel Optimal
$sha = (Get-FileHash -Algorithm SHA256 -LiteralPath $zip).Hash.ToLowerInvariant()
"$sha  $([IO.Path]::GetFileName($zip))" | Set-Content "$zip.sha256" -Encoding ascii
