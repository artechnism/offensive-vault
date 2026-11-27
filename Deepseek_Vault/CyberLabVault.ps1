<#
.SYNOPSIS
  ساخت ساختار Vault Obsidian برای CyberLab
.EXAMPLE
  .\New-CyberLabVault.ps1
  .\New-CyberLabVault.ps1 -Path "D:\Obsidian\CyberLab"
#>
param(
    [string]$Path = (Join-Path $HOME "Documents\CyberLab")
)

$ErrorActionPreference = "Stop"

function Write-File {
    param([string]$FullPath, [string]$Content)
    $dir = Split-Path $FullPath -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    if (-not (Test-Path $FullPath)) {
        Set-Content -Path $FullPath -Value $Content -Encoding UTF8
        Write-Host "  + $FullPath" -ForegroundColor Green
    } else {
        Write-Host "  = $FullPath (exists)" -ForegroundColor DarkGray
    }
}

function New-Dir {
    param([string]$FullPath)
    if (-not (Test-Path $FullPath)) {
        New-Item -ItemType Directory -Path $FullPath -Force | Out-Null
        Write-Host "  [dir] $FullPath" -ForegroundColor Cyan
    }
}

Write-Host "`n=== Building CyberLab Vault at: $Path ===" -ForegroundColor Yellow

# ---------- پوشه‌ها ----------
$dirs = @(
    "00-Dashboard",
    "01-Daily",
    "02-Classes",
    "03-Tools",
    "04-Labs",
    "05-BugBounty\Findings",
    "06-English",
    "07-Certs",
    "08-Videos",
    "99-Templates",
    "attachments"
)
foreach ($d in $dirs) { New-Dir (Join-Path $Path $d) }

# ---------- Dashboard ----------
Write-File (Join-Path $Path "00-Dashboard\Dashboard.md") @'
---
type: dashboard
tags: [dashboard, moc]
---

# 🎯 CyberLab Dashboard

## مسیرها
- [[Roadmap-8-Weeks]]
- [[Ravro-NikPardakht]]
- [[YouTube-Plan]]
- [[Interview-Questions]]

## کلاس‌ها
- [[WebPT]] | [[AndroidPT]] | [[RedTeam]] | [[BlueTeam]] | [[FortinetWebAdv]]

## ابزارهای در حال یادگیری
- [[ffuf]] 🔥
- [[BurpSuite]]

## امروز
- (link to today's daily note)

## گواهی‌نامه‌ها
- [[eJPT]] → [[OSCP]] → [[CRTP]] → [[BTL1]]
'@

Write-File (Join-Path $Path "00-Dashboard\Roadmap-8-Weeks.md") @'
---
type: roadmap
tags: [roadmap]
---
# 🗺️ Roadmap 8 Weeks

## هفته ۱–۲
- Lab: [[ESXi-Setup]] + [[AD-Lab]] + [[DVWA]]
- Web: PortSwigger SQLi/XSS/CSRF
- Tool: [[ffuf]], [[BurpSuite]]
- BugBounty: recon [[Ravro-NikPardakht]]
- Video: DVWA low
- English: OWASP Top 10

## هفته ۳–۴
- Web: SSRF, XXE, deserialization
- Android: MobSF, Frida
- RedTeam: AD enumeration, Kerberoasting
- BugBounty: اولین گزارش
- Video: DVWA medium

## هفته ۵–۶
- RedTeam: C2, lateral movement
- BlueTeam: Sysmon, detection
- Purple: MITRE ATT&CK
- Video: DVWA high + AD

## هفته ۷–۸
- HTB/PG: ۵–۱۰ ماشین
- BugBounty: retest + گزارش نهایی
- Video: جمع‌بندی
- English: mock interview
- Certs: [[eJPT]] → [[OSCP]]
'@

# ---------- Classes ----------
$classes = @{
    "WebPT"          = "webpt"
    "AndroidPT"      = "androidpt"
    "RedTeam"        = "redteam"
    "BlueTeam"       = "blueteam"
    "FortinetWebAdv" = "fortinet"
}
foreach ($c in $classes.GetEnumerator()) {
    Write-File (Join-Path $Path "02-Classes\$($c.Key).md") @"
---
type: class
tags: [class, $($c.Value)]
---
# $($c.Key)

## موضوعات
- 

## نکات کلیدی
- 

## منابع
- 

## جلسات
- 
"@
}

# ---------- Tools ----------
Write-File (Join-Path $Path "03-Tools\ffuf.md")
---
type: tool
category: web
status: learning
tags: [tool, fuzzing, webpt]
---
# ffuf

## خلاصه
Fast web fuzzer — content discovery, parameter fuzzing, vhost.

## فلگ‌های مهم
| Flag | کاربرد |
|------|--------|
| `-u` | URL با FUZZ |
| `-w` | wordlist |
| `-mc` | match codes |
| `-fc` | filter codes |
| `-fs` | filter size |
| `-ac` | auto-calibrate |
| `-e` | extension |
| `-mode clusterbomb` | چند wordlist |
| `-rate` | محدودیت نرخ (باگ‌بانتی!) |
| `-x` | پروکسی Burp |

## دستورات تمرینی
```bash
ffuf -u http://LAB/FUZZ -w common.txt -mc 200,301 -ac
ffuf -u http://LAB/FUZZ -w wl.txt -e .php,.bak -ac
ffuf -u http://LAB/index.php?FUZZ=x -w params.txt -fs 0