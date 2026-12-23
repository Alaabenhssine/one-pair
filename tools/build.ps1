param(
    [ValidateSet('Android','Windows','All')][string]$Target='Windows',
    [string]$GodotPath='',
    [string]$PythonPath='',
    [switch]$AndroidDebug,
    [string]$AndroidOutput='',
    [string]$WindowsOutput='',
    # Where Gradle keeps its downloads (several hundred MB). Default: work\toolchain\gradle-home
    [string]$GradleHome='',
    # Build tools folder (Godot, SDK, Java, keystore). Default: ..\..\work\toolchain
    [string]$Toolchain=''
)
$ErrorActionPreference='Stop'
$projectRoot=Split-Path -Parent $PSScriptRoot
$toolchain=if ($Toolchain) { [IO.Path]::GetFullPath($Toolchain) } else { [IO.Path]::GetFullPath((Join-Path $projectRoot '..\..\work\toolchain')) }
if (-not $GodotPath) {
    $localEngine=Join-Path $toolchain 'godot\Godot_v4.6-stable_win64_console.exe'
    if (Test-Path -LiteralPath $localEngine) { $GodotPath=$localEngine }
    else { $GodotPath=(Get-Command godot -ErrorAction Stop).Source }
}
$presetPath=Join-Path $projectRoot 'export_presets.cfg'
$original=Get-Content -LiteralPath $presetPath -Raw
$presetChanged=$false
$originalJavaHome=$env:JAVA_HOME
$originalGradleHome=$env:GRADLE_USER_HOME
$originalJavaTool=$env:JAVA_TOOL_OPTIONS
# The AdMob plugin needs Godot's Gradle build (res://android/build).
$gradleBuild=$original -match 'gradle_build/use_gradle_build=true'
try {
    $updated=$original
    if (Test-Path -LiteralPath (Join-Path $toolchain 'templates\android_debug.apk')) {
        $forward=$toolchain.Replace('\','/')
        $updated=$updated.Replace('custom_template/debug=""','custom_template/debug="'+$forward+'/templates/android_debug.apk"')
        $updated=$updated.Replace('custom_template/release=""','custom_template/release="'+$forward+'/templates/android_release.apk"')
        $split=$updated.Split([string[]]@('[preset.1.options]'),2,[System.StringSplitOptions]::None)
        if ($split.Count -eq 2) {
            $split[1]=$split[1].Replace('/templates/android_debug.apk','/templates/windows_debug_x86_64.exe').Replace('/templates/android_release.apk','/templates/windows_release_x86_64.exe')
            $updated=$split -join '[preset.1.options]'
        }
        $env:GODOT_ANDROID_KEYSTORE_DEBUG_PATH=Join-Path $toolchain 'debug.keystore'
        $env:GODOT_ANDROID_KEYSTORE_DEBUG_USER='androiddebugkey'
        $env:GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD='android'
        # Release engine, signed with the existing local certificate for updates.
        # This is a direct-installation build, not production store signing.
        $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH=Join-Path $toolchain 'debug.keystore'
        $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER='androiddebugkey'
        $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD='android'
    }
    # Gradle builds ignore the custom APK templates, so the preset file is left
    # untouched (a failed rewrite on a full disk once emptied it).
    if ($gradleBuild) { $updated=$original }
    $presetChanged=$updated -ne $original
    if ($presetChanged) {
        [IO.File]::WriteAllText($presetPath,$updated,(New-Object Text.UTF8Encoding $false))  # no BOM: Godot cannot read one
    }
    if ($gradleBuild) {
        $freeGB=(Get-PSDrive -Name (Split-Path -Qualifier $projectRoot).TrimEnd(':')).Free/1GB
        if ($freeGB -lt 1.5) { throw ('Only {0:N1} GB free on the project drive; the Gradle build needs about 1.5 GB.' -f $freeGB) }
    }
    # A clean source checkout has no generated import cache yet.
    & $GodotPath --headless --editor --path $projectRoot --import
    if ($LASTEXITCODE -ne 0) { throw 'Project artwork import failed.' }
    if ($Target -in @('Android','All')) {
        $apkPath=if ($AndroidOutput) {
            $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($AndroidOutput)
        } else {
            Join-Path $projectRoot '..\One-Pair-Android.apk'
        }
        New-Item -ItemType Directory -Path (Split-Path -Parent $apkPath) -Force | Out-Null
        & $GodotPath --headless --path $projectRoot --script res://tools/check_services.gd
        if ($LASTEXITCODE -ne 0) { throw 'Google services setup is incomplete. See STORE-SETUP.md.' }
        $localJava=Join-Path $toolchain 'java\jdk-17.0.20.1+1'
        if (Test-Path -LiteralPath $localJava) { $env:JAVA_HOME=$localJava }
        if ($gradleBuild) {
            if (-not (Test-Path -LiteralPath (Join-Path $projectRoot 'android\build\build.gradle'))) {
                throw 'Android build template missing: res://android/build (see BUILD-NOTES.md, 0.69.0).'
            }
            # Keep Gradle and its downloaded libraries beside the other build tools.
            $env:GRADLE_USER_HOME=if ($GradleHome) { $GradleHome } else { Join-Path $toolchain 'gradle-home' }
            # Java on this PC cannot open its local socket in the default temp
            # folder ("Unable to establish loopback connection"); use a short one.
            $socketTemp=Join-Path (Split-Path -Parent $env:GRADLE_USER_HOME) 'tmp'
            New-Item -ItemType Directory -Path $socketTemp -Force | Out-Null
            $env:JAVA_TOOL_OPTIONS="-Djdk.net.unixdomain.tmpdir=$socketTemp"
        }
        $androidExport=if($AndroidDebug){'--export-debug'}else{'--export-release'}
        & $GodotPath --headless --path $projectRoot $androidExport Android $apkPath
        if ($LASTEXITCODE -ne 0) { throw 'Android export failed.' }
        if (-not $PythonPath) {
            $bundledPython=Join-Path $env:USERPROFILE '.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe'
            if (Test-Path -LiteralPath $bundledPython) { $PythonPath=$bundledPython }
            else { $PythonPath=(Get-Command python -ErrorAction Stop).Source }
        }
        $sdkBuildTools=Join-Path $toolchain 'android-sdk\build-tools\35.0.1'
        if (-not (Test-Path -LiteralPath $sdkBuildTools)) {
            $sdkBuildTools=(Get-ChildItem -LiteralPath (Join-Path $env:ANDROID_HOME 'build-tools') -Directory | Sort-Object Name -Descending | Select-Object -First 1).FullName
        }
        $debugKey=Join-Path $toolchain 'debug.keystore'
        if (-not (Test-Path -LiteralPath $debugKey)) { $debugKey=Join-Path $env:USERPROFILE '.android\debug.keystore' }
        if ($gradleBuild) {
            # Gradle merges manifests itself; just confirm the signature.
            & (Join-Path $sdkBuildTools 'apksigner.bat') verify $apkPath
            if ($LASTEXITCODE -ne 0) { throw 'Android signature verification failed.' }
        } else {
            # The prebuilt (non-Gradle) export needs its provider authorities repaired.
            & $PythonPath (Join-Path $PSScriptRoot 'fix_android_providers.py') $apkPath --build-tools $sdkBuildTools --keystore $debugKey --work-dir (Join-Path $projectRoot '.godot\provider-fix')
            if ($LASTEXITCODE -ne 0) { throw 'Android provider validation failed.' }
            # Godot's original v4 sidecar no longer matches the repaired APK.
            $oldSidecar=$apkPath+'.idsig'
            if (Test-Path -LiteralPath $oldSidecar) { Remove-Item -LiteralPath $oldSidecar }
        }
    }
    if ($Target -in @('Windows','All')) {
        $exePath=if ($WindowsOutput) {
            $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($WindowsOutput)
        } else {
            Join-Path $projectRoot '..\One-Pair-Windows\One Pair.exe'
        }
        New-Item -ItemType Directory -Path (Split-Path -Parent $exePath) -Force | Out-Null
        & $GodotPath --headless --path $projectRoot --export-release Windows $exePath
        if ($LASTEXITCODE -ne 0) { throw 'Windows export failed.' }
    }
} finally {
    $env:JAVA_HOME=$originalJavaHome
    $env:GRADLE_USER_HOME=$originalGradleHome
    $env:JAVA_TOOL_OPTIONS=$originalJavaTool
    if ($presetChanged) { [IO.File]::WriteAllText($presetPath,$original,(New-Object Text.UTF8Encoding $false)) }
    Remove-Item Env:GODOT_ANDROID_KEYSTORE_DEBUG_PATH -ErrorAction SilentlyContinue
    Remove-Item Env:GODOT_ANDROID_KEYSTORE_DEBUG_USER -ErrorAction SilentlyContinue
    Remove-Item Env:GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD -ErrorAction SilentlyContinue
    Remove-Item Env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH -ErrorAction SilentlyContinue
    Remove-Item Env:GODOT_ANDROID_KEYSTORE_RELEASE_USER -ErrorAction SilentlyContinue
    Remove-Item Env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD -ErrorAction SilentlyContinue
}
