# Requires Android SDK build-tools 34.0.0 + platforms/android-28, and a JDK 17.
# Run make-icons.ps1 first: the icon is generated from the NOS TV APK and is not stored in the repo.
param(
    [string]$Sdk = $(if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { "D:\Programas\AndroidSDK" }),
    [string]$JavaHome = $(if ($env:JAVA_HOME) { $env:JAVA_HOME } else { "C:\Program Files\Java\jdk-17" })
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$sdk = $Sdk
$bt = "$sdk\build-tools\34.0.0"
$jar = "$sdk\platforms\android-28\android.jar"
$env:JAVA_HOME = $JavaHome
$java = "$env:JAVA_HOME\bin"
$out = "$root\build"

if (Test-Path $out) { Remove-Item -Recurse -Force $out }
New-Item -ItemType Directory -Force "$out\res", "$out\classes", "$out\dex" | Out-Null

& "$bt\aapt2.exe" compile --dir "$root\res" -o "$out\res\res.zip"
if ($LASTEXITCODE) { throw "aapt2 compile falhou" }
& "$bt\aapt2.exe" link -I $jar --manifest "$root\AndroidManifest.xml" -o "$out\unsigned.apk" "$out\res\res.zip"
if ($LASTEXITCODE) { throw "aapt2 link falhou" }

$sources = Get-ChildItem -Recurse "$root\src" -Filter *.java | ForEach-Object { $_.FullName }
& "$java\javac.exe" --release 8 -classpath $jar -d "$out\classes" -encoding UTF-8 $sources 2>&1 | Out-Host
if ($LASTEXITCODE) {
    & "$java\javac.exe" -source 8 -target 8 -bootclasspath $jar -d "$out\classes" -encoding UTF-8 $sources
    if ($LASTEXITCODE) { throw "javac falhou" }
}

$classes = Get-ChildItem -Recurse "$out\classes" -Filter *.class | ForEach-Object { $_.FullName }
& "$bt\d8.bat" --release --min-api 21 --lib $jar --output "$out\dex" $classes
if ($LASTEXITCODE) { throw "d8 falhou" }

Push-Location "$out\dex"
& "$java\jar.exe" uf "$out\unsigned.apk" classes.dex
Pop-Location

& "$bt\zipalign.exe" -f -p 4 "$out\unsigned.apk" "$out\aligned.apk"
if ($LASTEXITCODE) { throw "zipalign falhou" }

$ks = "$root\atalhonos.jks"
if (-not (Test-Path $ks)) {
    & "$java\keytool.exe" -genkeypair -keystore $ks -storepass atalhonos -keypass atalhonos `
        -alias limpar -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=jd164 Atalho NOS"
}
& "$bt\apksigner.bat" sign --ks $ks --ks-pass pass:atalhonos --key-pass pass:atalhonos `
    --out "$root\AtalhoNOS.apk" "$out\aligned.apk"
if ($LASTEXITCODE) { throw "apksigner falhou" }

& "$bt\apksigner.bat" verify "$root\AtalhoNOS.apk"
Get-Item "$root\AtalhoNOS.apk" | Select-Object Name, Length

