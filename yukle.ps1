# Tek seferlik yukleme: degisiklikleri commit'leyip GitHub'a gonderir.
# Kullanim:  .\yukle.ps1            (otomatik mesaj)
#            .\yukle.ps1 "mesaj"    (kendi mesajin)

param([string]$Mesaj)

$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot
$git = (Get-Command git -ErrorAction SilentlyContinue).Source
if (-not $git) { $git = "C:\Program Files\Git\cmd\git.exe" }
if (-not (Test-Path $git)) { throw "git bulunamadi. Git kurulu mu?" }

if (-not $Mesaj) { $Mesaj = "Guncelleme: " + (Get-Date -Format "yyyy-MM-dd HH:mm:ss") }

& $git add -A
& $git diff --cached --quiet
if ($LASTEXITCODE -ne 0) {
    & $git commit -m $Mesaj
    Write-Host "Commit olusturuldu: $Mesaj" -ForegroundColor Green
} else {
    Write-Host "Commit edilecek degisiklik yok." -ForegroundColor DarkGray
}

$bekleyen = [int](& $git rev-list --count "@{u}..HEAD" 2>$null)
if ($bekleyen -gt 0) {
    & $git push
    Write-Host "$bekleyen commit GitHub'a gonderildi." -ForegroundColor Green
} else {
    Write-Host "Gonderilecek commit yok." -ForegroundColor DarkGray
}
