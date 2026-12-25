# Göç Yolu (prototip 0.3.0)

Ortaokul öğrencileri için göç kavramını (göç / günlük hareket, neden / sonuç, göç alan ve göç veren yerdeki etkiler, gözlem / genelleme) öğrencilerin yazdığı bir öykü üzerinden işleyen, çevrim dışı çalışan 2B anlatı oyunu. TÜBİTAK 2204-B hazırlığı için yapılmıştır.

- **Motor:** Godot **4.7.2** (stable, resmî sürüm), GDScript, Compatibility (OpenGL 3.3) oluşturucu.
- **Ekran:** 640 × 360 mantıksal çözünürlük, pencere 1280 × 720, oran korunarak ölçeklenir.
- **İnternet:** Gerekmez. Oyun hiçbir yere veri göndermez.
- **Görseller:** Bu proje için kodla üretilen özgün piksel sanat (karakterler, portreler, eşyalar, zeminler). Hiçbir oyunun görseli, karakteri, yazı tipi ya da müziği kullanılmadı. Ayrıntı: `docs/gorsel_kayitlari.md`.

## Çalıştırma

1. Godot 4.7.2'yi açın (bu bilgisayarda: `Desktop\Godot_v4.7.2-stable_win64.exe`).
2. "İçe aktar" ile bu klasördeki `project.godot` dosyasını seçin.
3. F5 ile oynatın.

Windows paketi bu sürümde **hazırlanmadı**: bilgisayarda Godot dışa aktarma şablonları kurulu değil. Şablonlar kurulduktan sonra Proje > Dışa Aktar > Windows Desktop ile `.exe` alınabilir.

## Kontroller

| Eylem | Tuş |
|---|---|
| Yürü | Yön tuşları / W A S D |
| Konuş, incele, devam | E / Enter |
| Geri, duraklat | Esc |
| Yol Defteri | Tab |
| Köken etiketlerini göster (öğretmen için) | F3 (konuşma açıkken) |

Tuşlar Ayarlar'dan değiştirilebilir. Ayarlar'da ayrıca anında metin, ses kapatma ve yazı boyutu var. Fare zorunlu değil.

## Köy ve şehir: göçün iki yerdeki etkileri (0.3.0)

Öğrencilerin yazdığı öykü kampüste (S07) biter. Ardından iki gün daha oynanır. Bu günler öğrenci öyküsü değil, öğretim etkinliğidir. Dayanakları `docs/03_koyden_kente_goc_etkileri.md` dosyasındaki literatür taramasıdır.

| Gün | Sahne ve mekânlar | Ne yaşanıyor |
|---|---|---|
| 3 | S08 Ninemin köyü: meydan, ninenin evi, fındık bahçesi | Köyde göçün sonuçları: azalan nüfus, kapalı okul, yalnız kalan yaşlılar, hasada yetmeyen el, şehirden gelen parayla onarılan evler, köye dönüp kooperatif kuran genç, mevsimlik işçiler. |
| 4 | S09 Şehirde mahalle: sokak, köy derneği, kuzen Selim'in evi | Şehirde göçün sonuçları: kira ve barınma, sigortalı ya da güvencesiz iş, gecekondudan apartmana dönüşüm, hemşehri derneğinde dayanışma, yalnızlık ve baş etme, "köylü" sözüyle damgalama. |

**Etki Haritası.** Yol Defteri'nde yeni bir sekme. Etkiler iki yere (köyde, şehirde) ve dört boyuta (toplumsal, ekonomik, psikolojik, kültürel) yazılır. Yön renkle değil işaretle gösterilir: (+), (−), (±).

**Kararlar sonraki günü değiştirir.** Nineye görüntülü aramayı öğretmek ya da numarayı kâğıda yazmak, S09'daki telefon sahnesini değiştirir. Hasat için imece, mevsimlik işçi ya da kooperatif seçimi, şehirdeki derneği üç farklı biçimde etkiler. Selim'e yapılan iş ve ev önerileri bölüm sonu yansımasında görünür. Hiçbir seçim puanlanmaz.

## Mekânlar (0.2.0)

Her sahnenin bir ana mekânı ve bazılarının gezilebilir alt mekânları var. Alt mekânlar aynı öykü dosyasını kullanır.

| Sahne | Mekânlar | Öğretim amacı |
|---|---|---|
| S01 | Otobüs terminali → cadde ve kayıt noktası | Kalkış/varış panoları; ailesiyle taşınan Nur ile her hafta köyüne gidip dönen Can'ı karşılaştırma (göç / gidip gelme). |
| S02 | Yurt odası ↔ yurt koridoru (isteğe bağlı) | Memleket panosu: raptiyelerle göç alan yer fikri; tek yurdun bilgisiyle genelleme yapılamayacağı. |
| S06 | Yurt önü → metro peronu → metro vagonu | Hat şeması; her gün işe gidip dönen yolcular (günlük hareket) ile ailesiyle taşınan Zeynep (göç). |

Alt mekân karakterleri ve konuşmaları `temsili_diyalog` ya da `ogretim_etkinligi` köken etiketi taşır; öğrenci metninde geçmezler.

## Oyunun içeriği

- **Öykü (öğrenci metni, `Downloads\göçyolu hikaye.docx`):** S01 cadde ve kayıt · S02 yurt odası (valiz yerleştirme, ilk arkadaş) · S03 yemekhane sırası (harita kartı) · S04 iki telefon · S05 çamaşır odası (ilk gün biter, kayıt) · S06 ikinci gün, ilk metro (hareket kartları) · S07 okul günü, bölüme varış. "Yazılan bölüm burada sona erdi" ekranıyla biter.
- **Yol Defteri:** Gördüm / Düşündüm / Merak ettim. Düşündüm notları değiştirilebilir, öğrenci kendi notunu ekleyebilir. Puanlanmaz.
- **İki Yerde Birden:** Öykü dışında, kurgusal "Örnek veri" ile köy ve kent etkinliği (5 adım).
- **Değerlendirme:** Form A ve Form B (K1–K5). Araştırma kaydı varsayılan olarak kapalıdır.
- **Öğretmen ekranı:** PIN, araştırma modu, grup (deney/kontrol), 0–2 puanlama, eksik yanıt kodları, kör puanlama tablosu, CSV dışa aktarma (yanıtlar ve oyun içi ölçüler ayrı), verileri silme.

Öğretmen belgeleri: `docs/ogretmen_paketi/`. Araştırma dosyası: `docs/01_arastirma.md`. Araştırma tasarımı (desen, örneklem, takvim): `docs/02_arastirma_tasarimi.md`. Test raporu: `docs/test_raporu.md`.

## Klasörler

```
data/story/tr/S01–S07.json  öykü düğümleri (metin, seçimler, bayraklar, köken etiketi)
data/story/tr/flags.json    bayrakların izin verilen değerleri
data/story/tr/cards.json    harita kartı karşılaşmaları
data/rooms/S01–S07.json     oda yerleşimi, nesneler, kişiler, çıkış koşulu
data/assessment/            Form A, Form B, puanlama ölçütü
data/activities/            İki Yerde Birden verileri (kurgusal)
scripts/                    oyun kodu (main.gd akış, room.gd oda, dialogue_runner.gd diyalog)
scripts/ui/                 arayüz ekranları
tests/                      otomatik testler ve ekran görüntüsü betiği
docs/                       araştırma, öğretmen paketi, görsel kayıtları, test raporu
```

## Öğrenciler için: diyalog değiştirme (kod bilgisi gerekmez)

Her konuşma satırı bir "düğüm"dür. Örnek, `data/story/tr/S01.json`:

```json
"intro_3": {"origin": "temsili_diyalog", "speaker": "İç ses", "text": "Bir dakika… Şu kocaman ekrandaki ayakkabı, bizim dükkândan büyük!", "next": "intro_4"},
```

- Yalnızca `"text"` içindeki tırnaklı yazıyı değiştirin. Tırnak işaretlerini ve virgülleri silmeyin.
- `"speaker"` konuşanın adıdır. `"next"` sonraki düğümdür.
- `"origin"` metnin kaynağıdır: `ogrenci_olayi` (öğrencinin öyküsü), `temsili_diyalog` (öyküye uygun eklenen konuşma), `ogretim_etkinligi` (öğretim amaçlı bölüm).

**Bir seçimin sonucunu değiştirme.** Seçimler `"choices"` listesindedir:

```json
{"id": "kopek", "label": "Köpeği izle.", "set": {"first_observation": "kopek"}, "next": "dog_1"}
```

`"label"` düğmede görünen yazıdır; `"next"` o seçimden sonra açılacak düğümdür. Başka bir düğüme göndermek için `"next"` değerini o düğümün adıyla değiştirin. `"set"` içindeki bayrak değerleri yalnız `flags.json` dosyasında izin verilenlerden biri olabilir.

Oyun her açılışta bütün dosyaları denetler. Yazım hatası, olmayan bir düğüm adı ya da izin verilmeyen bir bayrak değeri varsa açılışta hatanın hangi dosyada ve hangi düğümde olduğu listelenir. Değişiklikten sonra testleri de çalıştırın (aşağıda).

**Üniversite adını değiştirme:** `data/rooms/S07.json` içindeki `"campus_name"` değeri.

## Testler

```powershell
& "<Godot klasörü>\Godot_v4.7.2-stable_win64_console.exe" --headless --path . res://tests/test_runner.tscn
```

Çıkış kodu 0 ise bütün testler geçmiştir; sonuç ayrıca `%APPDATA%\Godot\app_userdata\Göç Yolu\son_test_sonucu.txt` dosyasına yazılır. Ekran görüntüleri için (pencere açılır):

```powershell
& "<Godot klasörü>\Godot_v4.7.2-stable_win64_console.exe" --path . res://tests/screenshots.tscn
```

## Kayıt dosyaları

- Oyun kaydı: `%APPDATA%\Godot\app_userdata\Göç Yolu\kayit\goc_yolu_kayit.json` (sürümlü JSON; her kayıtta bir önceki sağlam kayıt `_yedek` dosyasına alınır; bozuk kayıtta yedekten devam edilir).
- Ayarlar: `ayarlar.cfg`. Araştırma verileri: `arastirma\` (yalnız araştırma modu açıkken).

## Bilinen sınırlılıklar

- Ses dosyası yok (konuşma sesi kodla üretilen kısa bir bip); ses olayları yazılı altyazıyla gösteriliyor.
- Portreler henüz yok.
- Gerçek öğrencilerle oyun testi yapılmadı; A/B formlarının eşdeğerliği doğrulanmadı.
- Windows `.exe` paketi hazırlanmadı (dışa aktarma şablonu kurulu değil).
