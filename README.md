# Turbo Race (Defold)

Defold ile yapılan 3D yarış oyunu.

## Kontroller

Oyunun tamamı dokunmatik ile oynanabilir (menüler, araç/renk seçimi, yarış,
duraklatma, sonuç ekranı).

- **Direksiyon:** sol alttaki `<` `>` tuşları (basılı tutulur)
- **Gaz / Fren:** sağ alttaki pedallar
- **Nitro:** alt ortadaki NITRO düğmesi
- **Duraklat:** üst ortadaki düğme
- **2 oyuncu:** her yarım ekranın kendi düğmeleri vardır, çoklu dokunuş desteklenir
- **Klavye (isteğe bağlı):** 1. oyuncu W/S/A/D + SHIFT/SPACE + P/ESC + R + M,
  2. oyuncu ok tuşları + ENTER/RSHIFT

## Yol kaplamaları

Yol üzerinde iki tehlike bölgesi rastgele yerlerde oluşur ve artık her biri
kendi dokusuyla çizilir:

- **Bozuk yol (rough):** açık gri, çatlaklı/beton görünümlü doku (`textures/rough.png`),
  araç burada zıplar ve savrulur.
- **Kaygan zemin (oil):** koyu mavi, buz/yağ görünümlü doku (`textures/ice.png`),
  araç burada tutunamaz.

Dokular `materials/zone.material` + `zone.vp` / `zone.fp` shader'ı ile çizilir;
doku tekrarı (`uv_scale`) yol parçasının uzunluğuna göre ayarlanır, böylece
desen yoğunluğu pist boyunca sabit kalır. Modeller:
`models/zone_rough.model`, `models/zone_slip.model`.

## Gece şehri binaları

**GECE ŞEHRİ** haritasında binalar düz renkli kutular değil, gerçek bir şehir
silueti gibi kurulur:

- Her bina **podyum (zemin kat) + kule + üst geri çekilme (setback) + çatı
  detayı** (anten, klima bloğu, su deposu, ışık kulesi) parçalarından oluşur.
- Pencereler `materials/city.fp` shader'ında **dünya koordinatlarında metre
  bazlı** bir ızgara olarak çizilir: 3.3 m kat yüksekliği, 2.8 m pencere aralığı,
  pencere ortasında ince kayıt çıtası.
- Pencerelerin bir kısmı sıcak (sarı) bir kısmı soğuk (mavi-beyaz) yanar;
  zemin katlarda dükkan vitrinleri daha yoğun parlıyor.
- Uzaktaki binalarda ızgara pikselden küçük kalacağı için pencere deseni
  yumuşak, kat bazlı bir parlamaya geçer (titreme/moiré olmaz).
- Model: `models/city.model` (+ `game/city.go`, `game/city.factory`), şehir
  binaları `game.script` içindeki `city_building()` ile kurulur.

## Yol kenarı dekorları

Bariyerlerin hemen dışına (pist merkezinden 19.5-26.5 birim) her haritada
dekorasyonlar dizilir (`game.script` içindeki `roadside()`):

- **ORMAN / KAR:** çam ağaçları (KAR'da kar tutmuş yeşil çamlar), çalılar ve
  kayalar.
- **SAKURA:** pembe taçlı ağaçlar, pembe çalılar ve taşlar.
- **ÇÖL / MARS:** kaktüsler, kaya kümeleri ve kuru çalılar; MARS'ta kızıl
  kayalar.
- **GECE ŞEHRİ:** direkli sokak lambaları (sıcak sarı başlık), saksılar ve
  neon tabelalar.

Dekorlar pistin başka bir bölümüne veya bir binanın tabanına denk gelirse
yerleştirilmez; böylece ne yolun üstünde ne de binaların içinde kalırlar.
Yalnızca görseldirler, çarpışma kutuları yoktur.

## Çizim bütçesi (draw call sınırı)

Gece şehrinde 62 bina (podyum + kule + setback + çatı detayları), yol parçaları,
bariyerler, yol kenarı dekorları ve araçlar birlikte kare başına ~1500 model
çizimi üretir. Defold'un
varsayılan `[graphics] max_draw_calls = 1024` sınırı aşıldığında motor fazlalık
çizimleri sessizce atlar; bu durumda oyuncunun arabası, start çizgisi ve yakın
nesneler görünmez olur. Bu yüzden `game.project` içinde:

- `[graphics] max_draw_calls = 8192` — sınırın üstünde geniş pay bırakır.
- `[model] max_count = 4096` ve `[collection] max_instances = 16384` — bina ve
  araç parçalarının örnek sayısı için pay.

Yeni bina/parça eklerken çizim sayısı artar; sınır `game.project` içindeki
`[graphics]` bölümünden ( `[render]` değil) ayarlanır.

## Engeller

Yarış başlarken engeller (varil, bariyer, kaya blokları) pistte rastgele
yerlere dağıtılır; her yeni yarışta dizilim farklıdır.

- Engeller yolun **tek bir şeridinde** toplanır, karşı şerit her zaman açık
  kalır; hiçbir noktada yol tamamen kapanmaz ve araç engeller arasında
  sıkışıp kalmaz.
- İlk engeller start çizgisinden sonra, son bölümde ise bitişe yakın engel
  çıkmaz.
- Menüdeki **ENGELLER** ayarı KAPALI yapılırsa pistte hiç engel oluşmaz.

## Okunabilirlik

Arayüzün tamamı 1280x720 tasarım uzayında çizilir ve ekrana orantılı olarak
gerilir. Yazıların küçük ekranlarda okunabilmesi için:

- Her metin en az 0.5 taban boyutunda çizilir; üstüne tüm yazılara uygulanan
  ortak 1.25 büyütme çarpanı eklenir (`hud.gui_script` içindeki `txt()`).
- İkincil yazı renkleri (`C_GRAY`, `C_DIM`) koyu zeminde kontrast için
  parlaklaştırıldı.
- Araç açıklamaları kart genişliğine sığacak şekilde kısa tutulur.
- Minimap 176 px'lik yuvarlatılmış bir çerçevede çizilir: koyu asfalt bandı
  üzerine parlak orta çizgi, turuncu start işareti ve araç noktalarına koyu
  hale. Pist örnekleme adımı 6'dır. HUD sahnesinin node sınırı `game/hud.gui`
  içinde `max_nodes: 1024` olarak ayarlıdır (Defold varsayılanı 512): menü
  düğümleri silinip aynı karede yarış HUD'u kurulurken ve 2 oyunculu modda iki
  minimap birlikte çizilirken 512 node yetmiyor, ikinci oyuncunun HUD'u eksik
  kalıyordu.

## Arayüz (Druid)

Menü ve yarış arayüzü çalışma anında (runtime) düğümlerle kurulur; etkileşim
katmanı [Druid](https://github.com/Insality/druid) ile yönetilir:

- `game.project` içinde `druid 1.4.2` ve zorunlu bağımlılığı `defold-event 21`
  tanımlıdır. Kütüphaneler ilk derlemede bir kez indirilir
  (`bob --root . resolve` ya da editörde *Project ▸ Fetch Libraries*).
- Menü, araç seçimi, duraklatma ve sonuç ekranlarındaki tüm butonlar Druid
  `button` bileşenidir (`hud.gui_script` içindeki `ui_button()`); tıklama
  düğümün görsel sınırlarından `gui.pick_node` ile alınır.
- Sürüş pedleri (gaz, fren, direksiyon, nitro) `game/ui/touch_pad.lua`
  içindeki **özel Druid bileşeni** ile çalışır. Bileşen input'u tüketmez, böylece
  2 oyunculu modda iki oyuncu aynı anda kendi pedlerine basabilir; her parmak
  kendi dokunuş kimliğiyle izlenir (`touch` + `touch_multi`).
- Druid buton geri çağrıları ekranı doğrudan yeniden kurmaz; eylem bir sonraki
  karede `flush_action()` ile uygulanır. Böylece Druid'in input döngüsü
  sırasında düğüm silinmez.

## Geliştirme

Defold 1.14.1 ile açılır (`game.project`).
Derleme çıktıları `build/` klasörüne gider ve depoya eklenmez.
Bağımlılıklar `.internal/lib` altında önbelleklenir (depoya eklenmez).

## GitHub'a gönderme

- **Otomatik (önerilen):** `otomatik.ps1` arka planda çalışır, her değişiklikte
  otomatik commit + push yapar. Bilgisayar açılışında kendiliğinden başlar.
- **Elle:** `.\yukle.ps1` veya mesajla `.\yukle.ps1 "mesaj"`

Otomatik yükleme günlüğü: `.otomatik-yukleme.log`

## Notlar

- `build/` ve `.internal/` klasörleri depoya dahil edilmez.
- Windows açılışında görev zamanlayıcıdaki **TurboRaceOtomatik** görevi izleyiciyi başlatır.
  Kapatmak için: `schtasks /end /tn TurboRaceOtomatik` ve `schtasks /change /tn TurboRaceOtomatik /disable`
