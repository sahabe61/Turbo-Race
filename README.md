# Turbo Yarış (Defold)

Defold ile yapılan 3D yarış oyunu.

## Geliştirme

Defold 1.14.1 ile açılır (`game.project`).
Derleme çıktıları `build/` klasörüne gider ve depoya eklenmez.

## GitHub'a gönderme

- **Otomatik (önerilen):** `otomatik.ps1` arka planda çalışır, her değişiklikte
  otomatik commit + push yapar. Bilgisayar açılışında kendiliğinden başlar.
- **Elle:** `.\yukle.ps1` veya mesajla `.\yukle.ps1 "mesaj"`

Otomatik yükleme günlüğü: `.otomatik-yukleme.log`

## Notlar

- `build/` ve `.internal/` klasörleri depoya dahil edilmez.
- Windows açılışında görev zamanlayıcıdaki **DefoldYarisOtomatik** görevi izleyiciyi başlatır.
  Kapatmak için: `schtasks /end /tn DefoldYarisOtomatik` ve `schtasks /change /tn DefoldYarisOtomatik /disable`

