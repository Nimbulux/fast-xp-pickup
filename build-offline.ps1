# Offline build script for FastXPPickup (no network, no Gradle needed).
# Requires only a JDK (uses JDK 17 if present, else whatever javac is on PATH).
# Usage:  powershell -ExecutionPolicy Bypass -File build-offline.ps1
$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$stubs = Join-Path $root "offline-build\stubs"
$classes = Join-Path $root "offline-build\classes"
$jarOut = Join-Path $root "FastXPPickup-1.0.0.jar"

# Pick javac (prefer JDK 17/21/25 if installed)
$candidates = @(
    "C:\Program Files\Java\jdk-17.0.19\bin\javac.exe",
    "C:\Program Files\Java\jdk-21.0.11\bin\javac.exe",
    "C:\Program Files\Java\jdk-25.0.3\bin\javac.exe"
)
$javac = $null
foreach ($c in $candidates) { if (Test-Path $c) { $javac = $c; break } }
if (-not $javac) { $javac = (Get-Command javac).Source }
if (-not $javac) { throw "No javac found. Install a JDK." }
$jar = Join-Path (Split-Path $javac -Parent) "jar.exe"

# Clean previous output
if (Test-Path $classes) { Remove-Item $classes -Recurse -Force }
New-Item -ItemType Directory -Path $classes -Force | Out-Null

# 1) Compile plugin source + API stubs (target Java 17 -> runs on 1.19+ and 26.x servers)
$sources = @(Get-ChildItem $stubs -Recurse -Filter *.java | ForEach-Object FullName)
$sources += Join-Path $root "src\main\java\net\exstrasilly\fastxppickup\FastXPPickupPlugin.java"
& $javac -encoding UTF-8 --release 17 -d $classes $sources
if ($LASTEXITCODE -ne 0) { throw "javac failed" }

# 2) Package jar: ONLY the plugin's own classes + plugin.yml (never include stub classes!)
& $jar cf $jarOut -C $classes net -C (Join-Path $root "src\main\resources") .
if ($LASTEXITCODE -ne 0) { throw "jar failed" }

Write-Host "OK -> $jarOut"
