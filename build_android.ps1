# Run in PowerShell with Flutter and Android SDK installed. Creates a separate generated project.
$ErrorActionPreference = 'Stop'
$src = $PSScriptRoot
$target = Join-Path $src 'generated_android'
function Run-Flutter { & flutter @args; if ($LASTEXITCODE -ne 0) { throw "Flutter command failed: $args" } }
if (!(Get-Command flutter -ErrorAction SilentlyContinue)) { throw 'Flutter is missing from PATH. Install Flutter stable and Android Studio first.' }
if (Test-Path $target) { throw 'generated_android already exists. Preserve or rename it before regenerating.' }
Run-Flutter create --platforms=android --org org.example --project-name redcap_mobile_prototype --no-pub $target
Copy-Item (Join-Path $src 'pubspec.yaml') $target -Force
Copy-Item (Join-Path $src 'lib\*') (Join-Path $target 'lib') -Force
Remove-Item (Join-Path $target 'test\widget_test.dart') -ErrorAction SilentlyContinue
Copy-Item (Join-Path $src 'test\*') (Join-Path $target 'test') -Force
$manifest = Join-Path $target 'android\app\src\main\AndroidManifest.xml'
[xml]$xml = Get-Content $manifest -Raw
$ns='http://schemas.android.com/apk/res/android'
$app=$xml.manifest.application
$app.SetAttribute('label',$ns,'REDCap Workspace (Demo)')
$app.SetAttribute('allowBackup',$ns,'false')
$app.SetAttribute('usesCleartextTraffic',$ns,'false')
$permission=$xml.CreateElement('uses-permission');$permission.SetAttribute('name',$ns,'android.permission.INTERNET');[void]$xml.manifest.InsertBefore($permission,$app)
$xml.Save($manifest)
$gradle = Join-Path $target 'android\app\build.gradle.kts'
if(Test-Path $gradle){$g=Get-Content $gradle -Raw;$g=$g -replace 'minSdk\s*=\s*flutter\.minSdkVersion','minSdk = 24';Set-Content $gradle $g -Encoding utf8}
Push-Location $target
try { Run-Flutter pub get; Run-Flutter analyze --no-fatal-infos --no-fatal-warnings; Run-Flutter test; Run-Flutter build apk --debug; Write-Host "APK: $target\build\app\outputs\flutter-apk\app-debug.apk" } finally { Pop-Location }
