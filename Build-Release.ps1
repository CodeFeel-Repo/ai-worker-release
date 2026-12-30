param(
    [string]$SourceDir = "C:\02.SpringBoot\CodeFeel-Handy\web-ai",
    [string]$ReleaseDir = "C:\02.SpringBoot\CodeFeel-Handy\Web-AI-Release",
    [string]$RepoUrl = "https://github.com/CodeFeel-Repo/ai-worker-release.git",
    [string]$M2Repo = "C:\Users\cruis\.m2\repository",
    [string]$AppName = "AI Worker",
    [string]$AppUserModelId = "CodeFeel.AIWorker"
)

$ErrorActionPreference = "Stop"

# 1. pom.xml에서 버전 읽기
[xml]$pom = Get-Content (Join-Path $SourceDir "pom.xml") -Encoding UTF8
$version = $pom.project.version.Trim()
$tag = "v$version"
$zipName = "AI-Worker-Release-$version-windows-x64.zip"
$downloadUrl = "https://github.com/CodeFeel-Repo/ai-worker-release/releases/download/$tag/$zipName"

Write-Host "=== Building CodeFeel AI Worker Release $version ($tag) ===" -ForegroundColor Cyan

# 2. 아이콘 생성 (app.png / app.ico)
$iconPng = Join-Path $SourceDir "src\main\resources\icons\app.png"
$iconIco = Join-Path $SourceDir "release\app.ico"
& (Join-Path $SourceDir "release\Generate-Icon.ps1") -PngPath $iconPng -IcoPath $iconIco

# 3. Maven 오프라인 컴파일 (target 정리 후 compile)
$targetDir = Join-Path $SourceDir "target"
if (Test-Path $targetDir) { Remove-Item -Path $targetDir -Recurse -Force }
$mvnw = "C:\02.SpringBoot\CodeFeel-Handy\web\mvnw.cmd"
& $mvnw -f (Join-Path $SourceDir "pom.xml") compile -o "-Daether.syncContext.named.factory=noop"
if ($LASTEXITCODE -ne 0) { throw "Maven compile failed!" }

# 3-1. 네이티브 Windows 작업표시줄 통합 JNI DLL 빌드 (AI-Office 동일 방식)
$jdkHome = Split-Path -Parent (Split-Path -Parent (Get-Command javac).Source)
$nativeOut = Join-Path $targetDir "native"
& (Join-Path $SourceDir "release\Build-WindowsTaskbar.ps1") -OutputDirectory $nativeOut -JdkPath $jdkHome
if ($LASTEXITCODE -ne 0) { throw "windows-taskbar.dll build failed!" }
$dllDestDir = Join-Path $targetDir "classes\com\codefeel\webai"
New-Item -ItemType Directory -Path $dllDestDir -Force | Out-Null
Copy-Item -Path (Join-Path $nativeOut "windows-taskbar.dll") -Destination (Join-Path $dllDestDir "windows-taskbar.dll") -Force

# 4. Release 폴더 정리 (.git 유지)
if (-not (Test-Path $ReleaseDir)) {
    New-Item -ItemType Directory -Path $ReleaseDir -Force | Out-Null
}
Get-ChildItem -Path $ReleaseDir -Force | Where-Object { $_.Name -ne ".git" -and $_.Name -ne ".gitignore" } | ForEach-Object {
    Remove-Item -Path $_.FullName -Recurse -Force
}

# 5. AI-Worker.jar 생성 (매니페스트에 Implementation-Version 포함)
$classesDir = Join-Path $SourceDir "target\classes"
$manifestPath = Join-Path $SourceDir "target\MANIFEST.MF"
@"
Manifest-Version: 1.0
Main-Class: com.codefeel.webai.Launcher
Implementation-Title: CodeFeel AI Worker
Implementation-Version: $version
Implementation-Vendor: CodeFeel

"@ | Set-Content -Path $manifestPath -Encoding ASCII

$appJar = Join-Path $ReleaseDir "AI-Worker.jar"
& jar cfm $appJar $manifestPath -C $classesDir .
if ($LASTEXITCODE -ne 0) { throw "JAR packaging failed!" }

# 6. lib/ 의존성 복사 (Java 런타임 미포함)
$libDir = Join-Path $ReleaseDir "lib"
New-Item -ItemType Directory -Path $libDir -Force | Out-Null
$jarsToCopy = @(
    "$M2Repo\org\openjfx\javafx-controls\17.0.17\javafx-controls-17.0.17-win.jar",
    "$M2Repo\org\openjfx\javafx-graphics\17.0.17\javafx-graphics-17.0.17-win.jar",
    "$M2Repo\org\openjfx\javafx-base\17.0.17\javafx-base-17.0.17-win.jar",
    "$M2Repo\org\mariadb\jdbc\mariadb-java-client\3.5.8\mariadb-java-client-3.5.8.jar",
    "$M2Repo\org\xerial\sqlite-jdbc\3.54.1.0\sqlite-jdbc-3.54.1.0.jar",
    "$M2Repo\com\google\code\gson\gson\2.11.0\gson-2.11.0.jar"
)
foreach ($j in $jarsToCopy) {
    if (-not (Test-Path $j)) { throw "Missing dependency JAR: $j" }
    Copy-Item -Path $j -Destination $libDir -Force
}

# 7. Native Windows x64 GUI 런처 EXE 컴파일 (자바 런타임 미포함, AppUserModelID 고정)
$csc = "C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if (-not (Test-Path $csc)) { throw "csc.exe not found: $csc" }

$launcherTemplate = Get-Content (Join-Path $SourceDir "release\AIWorkerLauncher.cs") -Raw -Encoding UTF8
$launcherCs = Join-Path $SourceDir "target\AIWorkerLauncher.gen.cs"
$launcherTemplate.Replace("__APP_VERSION__", $version) | Set-Content -Path $launcherCs -Encoding UTF8
$updaterCs = Join-Path $SourceDir "release\PreLaunchUpdater.cs"

$exePath = Join-Path $ReleaseDir "$AppName.exe"
& $csc /nologo /target:winexe /platform:x64 /optimize+ "/win32icon:$iconIco" "/out:$exePath" `
    /r:System.Windows.Forms.dll /r:System.Drawing.dll /r:System.IO.Compression.dll /r:System.IO.Compression.FileSystem.dll /r:System.Web.Extensions.dll `
    $launcherCs $updaterCs
if ($LASTEXITCODE -ne 0) { throw "Launcher EXE build failed!" }
Copy-Item -Path $iconIco -Destination (Join-Path $ReleaseDir "app.ico") -Force

# 8. 상대경로 기반 .lnk 바로가기 생성 + AppUserModelID 설정 (작업표시줄 고정·아이콘 일치·중복 방지)
$lnkPath = Join-Path $ReleaseDir "$AppName.lnk"
$ws = New-Object -ComObject WScript.Shell
$sc = $ws.CreateShortcut($lnkPath)
$sc.TargetPath = $exePath
$sc.WorkingDirectory = $ReleaseDir
$sc.IconLocation = "$exePath,0"
$sc.Description = "CodeFeel AI Worker v$version"
$sc.Save()

# IPropertyStore로 PKEY_AppUserModel_ID 부여
$propHelperCode = @"
using System;
using System.Runtime.InteropServices;

public static class ShortcutAppId
{
    [ComImport, Guid("00021401-0000-0000-C000-000000000046")]
    private class ShellLink { }

    [ComImport, InterfaceType(ComInterfaceType.InterfaceIsIUnknown), Guid("0000010b-0000-0000-C000-000000000046")]
    private interface IPersistFile
    {
        void GetClassID(out Guid pClassID);
        int IsDirty();
        void Load([MarshalAs(UnmanagedType.LPWStr)] string pszFileName, uint dwMode);
        void Save([MarshalAs(UnmanagedType.LPWStr)] string pszFileName, bool fRemember);
        void SaveCompleted([MarshalAs(UnmanagedType.LPWStr)] string pszFileName);
        void GetCurFile([MarshalAs(UnmanagedType.LPWStr)] out string ppszFileName);
    }

    [ComImport, InterfaceType(ComInterfaceType.InterfaceIsIUnknown), Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99")]
    private interface IPropertyStore
    {
        int GetCount(out uint cProps);
        int GetAt(uint iProp, out PROPERTYKEY pkey);
        int GetValue(ref PROPERTYKEY key, out PROPVARIANT pv);
        int SetValue(ref PROPERTYKEY key, ref PROPVARIANT pv);
        int Commit();
    }

    [StructLayout(LayoutKind.Sequential, Pack = 4)]
    private struct PROPERTYKEY
    {
        public Guid fmtid;
        public uint pid;
    }

    [StructLayout(LayoutKind.Explicit)]
    private struct PROPVARIANT
    {
        [FieldOffset(0)] public ushort vt;
        [FieldOffset(8)] public IntPtr pwszVal;
    }

    public static void SetAppUserModelId(string lnkPath, string appId)
    {
        var link = new ShellLink();
        var persist = (IPersistFile)link;
        persist.Load(lnkPath, 2); // STGM_READWRITE
        var store = (IPropertyStore)link;
        var key = new PROPERTYKEY { fmtid = new Guid("9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3"), pid = 5 };
        var pv = new PROPVARIANT { vt = 31, pwszVal = Marshal.StringToCoTaskMemUni(appId) }; // VT_LPWSTR
        try
        {
            store.SetValue(ref key, ref pv);
            store.Commit();
            persist.Save(lnkPath, true);
        }
        finally
        {
            Marshal.FreeCoTaskMem(pv.pwszVal);
        }
    }
}
"@
if (-not ("ShortcutAppId" -as [type])) {
    Add-Type -TypeDefinition $propHelperCode -Language CSharp
}
[ShortcutAppId]::SetAppUserModelId($lnkPath, $AppUserModelId)

# 9. README.md & Build-Release.ps1 복사
Copy-Item -Path (Join-Path $SourceDir "release\README.md") -Destination (Join-Path $ReleaseDir "README.md") -Force
Copy-Item -Path (Join-Path $SourceDir "Build-Release.ps1") -Destination (Join-Path $ReleaseDir "Build-Release.ps1") -Force

# 10. update-manifest.json 초기 생성 (ZIP sha256은 압축 직후 채움)
$releasedAt = (Get-Date).ToString("yyyy-MM-ddTHH:mm:ssK")
$manifestObj = [ordered]@{
    appName        = "CodeFeel AI Worker"
    version        = $version
    tag            = $tag
    appUserModelId = $AppUserModelId
    assetName      = $zipName
    downloadUrl    = $downloadUrl
    sha256         = ""
    minJavaVersion = 17
    runtimeBundled = $false
    releasedAt     = $releasedAt
}
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$manifestJsonPath = Join-Path $ReleaseDir "update-manifest.json"
[System.IO.File]::WriteAllText($manifestJsonPath, ($manifestObj | ConvertTo-Json -Depth 5), $utf8NoBom)

# 11. ZIP 아카이브 생성 (.git, Build-Release.ps1, README.md, 기존 ZIP 제외)
$zipPath = Join-Path $ReleaseDir $zipName
$stageDir = Join-Path $env:TEMP ("ai-worker-zip-stage-" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $stageDir -Force | Out-Null
try {
    $includeItems = @("$AppName.exe", "$AppName.lnk", "AI-Worker.jar", "app.ico", "lib", "update-manifest.json")
    foreach ($item in $includeItems) {
        Copy-Item -Path (Join-Path $ReleaseDir $item) -Destination $stageDir -Recurse -Force
    }
    Compress-Archive -Path (Join-Path $stageDir "*") -DestinationPath $zipPath -Force
} finally {
    Remove-Item -Path $stageDir -Recurse -Force -ErrorAction SilentlyContinue
}

# 12. ZIP SHA-256 계산 후 update-manifest.json 갱신 (UTF-8 without BOM)
$sha256 = (Get-FileHash -Path $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
$manifestObj.sha256 = $sha256
[System.IO.File]::WriteAllText($manifestJsonPath, ($manifestObj | ConvertTo-Json -Depth 5), $utf8NoBom)

Write-Host "=== Release Build Complete ===" -ForegroundColor Green
Write-Host "Version : $version ($tag)"
Write-Host "EXE     : $exePath ($((Get-Item $exePath).Length) bytes)"
Write-Host "Shortcut: $lnkPath (AppUserModelID=$AppUserModelId)"
Write-Host "ZIP     : $zipPath ($((Get-Item $zipPath).Length) bytes)"
Write-Host "SHA-256 : $sha256"
