# Otomatik izleyici: proje klasorundeki degisiklikleri belirli araliklarla
# kontrol eder, commit'ler ve GitHub'a gonderir.
# Elle baslatmak icin:  powershell -ExecutionPolicy Bypass -File .\otomatik.ps1
# Bu dosya, "defold-yaris" klasorundeki her degisikligi otomatik yukler.

$ErrorActionPreference = "Continue"
Set-Location -LiteralPath $PSScriptRoot

# Sifre/parola soran pencereler acilmasin, islem takilmasin
$env:GIT_TERMINAL_PROMPT = "0"
$env:GCM_INTERACTIVE = "never"
$env:GIT_ASKPASS = "echo"

$log = Join-Path $PSScriptRoot ".otomatik-yukleme.log"
function Yaz([string]$m) {
    $satir = "[" + (Get-Date -Format "yyyy-MM-dd HH:mm:ss") + "] " + $m
    Add-Content -LiteralPath $log -Value $satir -Encoding utf8
    Write-Host $satir
}

# Ayni anda iki izleyici calismasin
$mutex = New-Object System.Threading.Mutex($false, "Global\defold-yaris-otomatik-yukleme")
if (-not $mutex.WaitOne(0)) {
    Yaz "Baska bir izleyici zaten calisiyor. Cikiliyor."
    exit 0
}

$git = (Get-Command git -ErrorAction SilentlyContinue).Source
if (-not $git) { $git = "C:\Program Files\Git\cmd\git.exe" }

$AralikSaniye = 10   # kac saniyede bir kontrol edilsin

Yaz "Izleyici basladi. Klasor: $PSScriptRoot | Kontrol araligi: ${AralikSaniye}s"

while ($true) {
    Start-Sleep -Seconds $AralikSaniye
    try {
        $degisiklik = & $git status --porcelain 2>&1
        if ($degisiklik -and "$degisiklik".Trim()) {
            $mesaj = "Otomatik guncelleme: " + (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
            & $git add -A 2>&1 | Out-Null
            & $git commit -m $mesaj 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0) { Yaz "Commit: $mesaj" }
        }

        $bekleyen = 0
        $say = & $git rev-list --count "@{u}..HEAD" 2>$null
        if ($say -match '^\d+$') { $bekleyen = [int]$say }

        if ($bekleyen -gt 0) {
            Yaz "Gonderiliyor: $bekleyen commit..."
            $push = & $git push 2>&1
            if ($LASTEXITCODE -eq 0) {
                Yaz "$bekleyen commit GitHub'a gonderildi."
            } else {
                Yaz ("Push basarisiz (internet yoksa sonra tekrar dener): " + (($push | Out-String).Trim()))
            }
        }
    } catch {
        Yaz ("HATA: " + $_.Exception.Message)
    }
}
