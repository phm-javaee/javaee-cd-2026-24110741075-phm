# ============================================================
#  ClubSign - 开发环境自检脚本
#  用法：powershell -ExecutionPolicy Bypass -File .\check-env.ps1
#  检查 JDK / Maven / MySQL / Tomcat / Git 及 GitHub 连通性
# ============================================================

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$results = New-Object System.Collections.Generic.List[object]

function Add-Result([string]$item, [bool]$ok, [string]$detail) {
    $results.Add([pscustomobject]@{ 检查项 = $item; 结果 = $(if ($ok) { '通过' } else { '未通过' }); 详情 = $detail })
}

function Get-Default([string]$varName, [string]$fallback) {
    $v = [Environment]::GetEnvironmentVariable($varName, 'Process')
    if ([string]::IsNullOrWhiteSpace($v)) { $fallback } else { $v }
}

$jdk    = Get-Default 'CLUBSIGN_JDK'    'D:\Java\jdk1.8.0_504'
$tomcat = Get-Default 'CLUBSIGN_TOMCAT' 'D:\apache-tomcat-9.0.121'
$maven  = Get-Default 'CLUBSIGN_MAVEN'  'D:\apache-maven-3.9.16'
$mysql  = Get-Default 'CLUBSIGN_MYSQL'  'C:\Program Files\MySQL\MySQL Server 8.0'
$gitDir = Get-Default 'CLUBSIGN_GIT'    'C:\Program Files\Git'

Write-Host "`n==== ClubSign 开发环境自检 ====`n" -ForegroundColor Cyan

# 1. JDK
$javac = Join-Path $jdk 'bin\javac.exe'
if (Test-Path $javac) {
    $jv = (& $javac -version 2>&1) -join ' '
    Add-Result 'JDK 1.8' ($jv -match '1\.8') $jv
} else { Add-Result 'JDK 1.8' $false "未找到 $javac" }

# 2. Maven
$mvn = Join-Path $maven 'bin\mvn.cmd'
if (Test-Path $mvn) {
    $env:JAVA_HOME = $jdk
    $out = (& $mvn -v 2>&1) -join ' '
    $ver = ([regex]::Match($out, 'Apache Maven\s+([\d\.]+)')).Groups[1].Value
    if (-not $ver) { $ver = ($out -split "`n")[0] }
    Add-Result 'Maven' ([bool]$ver) "mvn $ver（构建使用 JDK 8）"
} else { Add-Result 'Maven' $false "未找到 $mvn" }

# 3. MySQL 服务与库
$svc = Get-Service -Name 'MySQL80' -ErrorAction SilentlyContinue
$dbOk = $false; $dbDetail = 'MySQL80 服务未安装或未运行'
if ($svc -and $svc.Status -eq 'Running') {
    $props = @{}
    $propFile = Join-Path $root 'src\main\java\db.properties'
    if (Test-Path $propFile) {
        Get-Content $propFile | ForEach-Object {
            if ($_ -match '^\s*([^#=]+?)\s*=\s*(.*)$') { $props[$matches[1]] = $matches[2] }
        }
    }
    $mysqlExe = Join-Path $mysql 'bin\mysql.exe'
    if ($props.Count -gt 0 -and (Test-Path $mysqlExe)) {
        $env:MYSQL_PWD = $props['jdbc.password']
        $q = "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='clubsign';"
        $cnt = (& $mysqlExe -h 127.0.0.1 -u $props['jdbc.username'] -N -e $q 2>$null)
        $env:MYSQL_PWD = $null
        $dbOk = ($cnt -as [int]) -ge 4
        $dbDetail = if ($dbOk) { "服务 Running，clubsign 库存在，共 $cnt 张表" } else { '服务 Running，但 clubsign 库或表缺失（执行 db-init.bat 初始化）' }
    } else {
        $dbOk = $true; $dbDetail = '服务 Running（未找到 db.properties，跳过库检查）'
    }
}
Add-Result 'MySQL 8' $dbOk $dbDetail

# 4. Tomcat
$startup = Join-Path $tomcat 'bin\startup.bat'
if (Test-Path $startup) {
    $verLine = (Select-String -Path (Join-Path $tomcat 'RELEASE-NOTES') -Pattern 'Apache Tomcat Version' -SimpleMatch -ErrorAction SilentlyContinue | Select-Object -First 1).Line
    $ver = ([regex]::Match([string]$verLine, '(\d+\.\d+\.\d+)')).Groups[1].Value
    if (-not $ver) { $ver = '9.x' }
    $listening = [bool](Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue)
    Add-Result 'Tomcat 9' $true ("{0}；8080 端口{1}" -f $ver, $(if ($listening) { '监听中' } else { '未监听（执行 start-tomcat.bat 启动）' }))
} else { Add-Result 'Tomcat 9' $false "未找到 $startup" }

# 5. Git
$gitExe = Join-Path $gitDir 'cmd\git.exe'
if (-not (Test-Path $gitExe)) { $gitExe = (Get-Command git -ErrorAction SilentlyContinue).Source }
if ($gitExe) {
    $gv = (& $gitExe --version 2>&1) -join ' '
    Add-Result 'Git' $true "$gv（$gitExe）"
} else { Add-Result 'Git' $false '未找到 git.exe，请安装 Git for Windows' }

# 6. GitHub 连通性
$httpOk = $false
try { $r = Invoke-WebRequest -Uri 'https://github.com' -Method Head -TimeoutSec 15 -UseBasicParsing; $httpOk = ($r.StatusCode -eq 200) } catch { }
if ($httpOk) { Add-Result '访问 github.com' $true 'HTTPS 200' }
else { Add-Result '访问 github.com' $false '无法访问 https://github.com（检查网络或代理）' }

# 7. 仓库远端可读
if ($gitExe -and (Test-Path (Join-Path $root '.git\config'))) {
    Push-Location $root
    $remote = (& $gitExe config --get remote.origin.url 2>&1) -join ''
    $ls = (& $gitExe ls-remote --heads origin 2>&1) -join "`n"
    Pop-Location
    if ($LASTEXITCODE -eq 0 -and $ls -match 'refs/heads/') {
        $heads = ($ls -split "`n" | Where-Object { $_ -match 'refs/heads/' } | ForEach-Object { ($_ -split "`t")[1] -replace 'refs/heads/', '' }) -join ', '
        Add-Result 'GitHub 远端读取' $true "origin=$remote；分支：$heads"
    } else {
        Add-Result 'GitHub 远端读取' $false "git ls-remote origin 失败：$($ls -split "`n" | Select-Object -First 2)"
    }
}

Write-Host ''
$results | Format-Table -AutoSize -Wrap | Out-String -Width 200 | Write-Host
$fail = ($results | Where-Object { $_.结果 -ne '通过' }).Count
if ($fail -eq 0) { Write-Host "全部检查通过（$($results.Count) 项）。`n" -ForegroundColor Green }
else { Write-Host "有 $fail 项未通过，请按详情处理。`n" -ForegroundColor Yellow }
