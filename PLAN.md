# Turbo Yarış 3D — Defold portu

## Durum (son güncelleme: 14.11.2026)
- [x] Defold 1.14.1 kurulu: `C:\Users\kayra\Documents\Defold\Defold.exe`
- [x] JDK 25: `C:\Users\kayra\Documents\Defold\packages\jdk-25.0.4.1+1\bin\java.exe`
- [x] `bob.jar` indirildi (238 MB): `C:\Users\kayra\AppData\Local\Temp\opencode\defold\bob.jar`
      (silinirse: https://d.defold.com/archive/ee283d4dad9fa451dd6399d83602e1dc25133681/bob/bob.jar)
- [ ] Minimal proje derleme testi (küp + kamera + render script)
- [ ] Aşama 1: 3D pist, araba fiziği, bölünmüş ekran, geri sayım, tur/sıralama
- [ ] Aşama 2: menü (8 araba / 6 harita / tur sayısı / bot zorluğu / ses ayarları)
- [ ] Aşama 3: engeller, minimap, HUD, ses (üretilen WAV), rekor kaydı, bitiş ekranı

## Kaynak oyun
`C:\Users\kayra\Downloads\yaris.html` (Three.js, tek dosya)
- 8 araba (max hız / ivme / yol tutuş / arazi / bozuk yol / yağ)
- 6 harita (Çöl, Orman, Gece Şehri, Kar, Mars, Sakura) — Catmull-Rom spline pist
- 2 oyuncu bölünmüş ekran veya 1 oyuncu + bot (3 zorluk)
- Nitro, fren, geri sayım, tur sayısı, sıralama, en iyi süre

## Notlar / kısıtlar
- Defold'ta çalışma anında mesh üretilemez → pist/duvar/araba hazır `cube.gltf`/`sphere.gltf`
  (builtins) örnekleriyle kurulacak.
- Bölünmüş ekran: özel render script + iki viewport.
- Ses: hazır dosya yok; WAV'lar PowerShell ile PCM olarak üretilecek.

## Derleme komutu
```
& "C:\Users\kayra\Documents\Defold\packages\jdk-25.0.4.1+1\bin\java.exe" -jar "C:\Users\kayra\AppData\Local\Temp\opencode\defold\bob.jar" --root <proje> --platform x86_64-win32 --archive build/game.darc build
```
