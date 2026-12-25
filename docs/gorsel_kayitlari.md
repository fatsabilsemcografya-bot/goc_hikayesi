# Görsel kayıtları ve sanat yönü

**Durum (23.12.2026, sürüm 0.2.0):** Görsel üretim aracı kullanılmadı. Bütün görseller bu proje için kodla yazılmış **özgün piksel sanattır**:

- `scripts/pixel_art.gd`: 16 × 24 px karakter kareleri (aşağı/yukarı/yan, 3 yürüme karesi; sol yön yan karenin aynası), 24 × 24 px konuşma portreleri. Şablonlar harf ızgarasıdır; saç, ten, giysi renkleri her karakterin `look` sözlüğünden gelir.
- `scripts/pixel_painter.gd`: tam sayı piksellere çizilen, 1 px koyu dış çizgili eşyalar (ranza, dolap, masa, çamaşır makinesi, servis tezgâhı, otobüs, kalkış panosu, mantar pano ve Türkiye haritası, turnike, hat şeması, vagon vb.) ve zemin desenleri (parke, karo, dama, asfalt, kaldırım, çim, peron).
- Konuşma kutusu: siyah zemin, beyaz çerçeve, portre, harf harf akan metin ve kodla üretilen kare dalga konuşma sesi (`scripts/ui/dialogue_box.gd`).

Sürüm 0.3.0'da köy ve mahalle için yeni eşyalar eklendi: taş ve kiremit çatılı köy evi, yarı yıkık gecekondu, köy çeşmesi, tarla, fındık ocağı, traktör, odun sobası, sedir, televizyon, vinç, kurye motoru, aile fotoğrafları, semaver, köy nüfus panosu, çuval ve ilan panosu.

Üslup, düşük çözünürlüklü piksel RPG geleneğinden (sınırlı palet, siyah konuşma kutusu) esinlenir; ancak hiçbir oyunun karakteri, sprite'ı, yazı tipi, müziği ya da haritası kopyalanmadı. Eşyalar üzerinde yazı yoktur; yalnız tabelalar, panolar ve ekranlar yazı taşır. Bir nesne seçildiğinde adı küçük bir kutuda görünür.

Öğrencilerin kendi çizimleri seçilirse aşağıdaki varlık listesi ve kayıt tablosu kullanılır.

## Sanat yönü kılavuzu

- **Bakış:** Yukarıdan hafif açılı, dört yönde hareket edilen, elle düzenlenmiş özgün piksel sanat. Başka bir oyunun karakterleri, haritaları, simgeleri ya da müziği kullanılmaz.
- **Motif:** Katlanmış yol haritası (etkileşim simgesi olarak kodda var: `CharacterArt.draw_map_icon`), kenarlarda küçük dikişler, valiz etiketleri.
- **Palet:** kırık beyaz kâğıt `#f2ebdd`, petrol yeşili `#1f5e5b`, kiremit `#b5523b`, sarı/hardal `#e3b23c`, açık mavi `#8cc3e0`, mürekkep `#2a2420`. Ölçme ekranları ayrı, soğuk gri-mavi zemin `#eef1f4` kullanır.
- **Mekân duygusu:** Şehirde yoğun siluetler; yurtta sıcak ahşap; kampüste geniş yürüyüş yolları. Kırsala yoksulluk, kente üstünlük çağrışımı yüklenmez.
- **Teknik:** 640 × 360 mantıksal çözünürlük, 16 × 16 karo, en yakın komşu filtreleme (`project.godot` içinde ayarlı). Metinler ayrı arayüz katmanında. Seçili öğe hem çerçeve hem simgeyle gösterilir. Hızlı yanıp sönme yok. Ses olaylarının yazılı karşılığı var.
- **Karakterler:** Kız: kumral saç, kahverengi göz, açık mavi ceket, kiremit valiz. Erkek: esmer, yeşil göz, petrol yeşili ceket, hardal valiz. İkisi de uzun boylu, yapılı ve güçlü; yetenekleri aynı.

## Varlık listesi ve oyuna ekleme yolu

| Varlık | Hedef | Oyuna nasıl eklenir |
|---|---|---|
| Ana karakterler | 4 yön × 3 kare, kare 32 × 48 px | `assets/characters/kiz_frames.tres` ve `erkek_frames.tres` adıyla bir SpriteFrames kaynağı; animasyon adları `asagi`, `yukari`, `sol`, `sag`. Dosya varsa `player.gd` geçici çizim yerine onu kullanır. Ayak noktası karenin alt ortası. |
| Oda arkadaşları (5), yurt görevlisi, kayıt görevlisi, çevre figürleri | Ana karakterle aynı ölçek | Şimdilik `data/rooms/*.json` içindeki saç/giysi renkleriyle çiziliyor. |
| Portreler | 24 × 24 px (2× gösterilir); ileride nötr, meraklı, şaşkın, gülümseyen | Bu sürümde `PixelArt.portrait(look)` ile üretiliyor. |
| Mekânlar | Otobüs terminali, cadde+kayıt, oda (S02/S04 ortak), yurt koridoru, yemekhane, çamaşır odası, yurt önü, metro peronu, metro vagonu, kampüs | Arka plan resmi olarak eklenebilir; çarpışma kutuları yine `data/rooms/*.json` içinde elle tanımlıdır. |
| Etkileşim nesneleri | Valiz, kitap, dolap, tepsi, iki telefon, paket, makine, tabela, harita kartı | Küçük ölçekte ayırt edilebilir olmalı. |
| Arayüz | Defter, harita imleci, konuşma paneli, seçim odağı | `scripts/ui/ui_kit.gd` temasında. |

## Görsel komutları (öğrencilerle seçilecek araçta kullanılmak üzere)

Komutların ilk dördü tasarım rehberinden alınmıştır; sonrakiler aynı dille eklenmiştir. Hiçbir komutta gerçek marka, logo, gerçek kampüs planı ya da yazı istenmez.

1. **Karakter referansı:** Göç Yolu adlı özgün Türkçe anlatı oyunu için üniversiteye yeni başlayan iki genç yetişkinin piksel sanat karakter paftasını oluştur. Biri kumral ve kahverengi gözlü genç kadın, diğeri esmer ve yeşil gözlü genç erkek. İkisi de uzun boylu, güçlü yapılı, doğal duruşlu. Birinde açık mavi ceket ve kiremit valiz, diğerinde petrol yeşili ceket ve hardal valiz. Önden, arkadan ve iki yandan aynı oranlarda göster. Yüz ifadeleri meraklı ve dikkatli. Düz renk kümeleri, temiz siluet, yumuşak gün ışığı. Şeffaf fon, yazısız, logosuz, gölgesiz. Karakterler birbirine değmesin.
2. **Yurt odası:** Hafif yukarıdan görülen, özgün 2B piksel sanat öğrenci yurdu odası. Üç ranza, altı küçük dolap, dar çalışma masaları, valiz için boş zemin, ortada açık yürüyüş koridoru ve altta görünür kapı. Ahşap, soluk turkuaz ve krem tonları. Sıkışıklığı eşyaların oranlarıyla hissettir. Sahneyi kalabalıklaştırma. İnsan, metin, konuşma kutusu, filigran ve perspektif kaçış noktası olmasın. 16:9 yatay kadraj. Mobilyalar ayrı oyun nesnelerine dönüştürülebilecek kadar belirgin olsun.
3. **Büyük cadde ve kampüs:** Aynı oyuna ait iki ayrı çevre çalışması üret. İlkinde öğleden sonra yoğun araç trafiği, yüksek binalar, yazısız reklam panoları, mağaza vitrinleri ve dar kaldırım bulunan tek bir cadde göster. İkincisinde geniş kampüs girişi, yol ayrımı, boş yön tabelaları ve uzakta bölüm binası yer alsın. Renk paleti, kamera yüksekliği ve karo ölçeği değişmesin. Gerçek kampüs planı veya gerçek marka logosu kullanma. Yazı ve karakter ekleme. İki resmi ayrı dosyalar halinde üret.
4. **Kırsal ve kentsel karşılaştırma kartları:** Aynı ışık, ölçek ve görsel özenle iki küçük piksel sanat kartı tasarla. Birinde hasat kasaları bulunan bakımlı bir köy bahçesi, diğerinde kentte bir öğrenci yurdunun girişi olsun. Nesneler kolay tanınsın. Sayı, etiket, ok, grafik ve metin ekleme. Üst bölümde oyun arayüzü için sakin bir alan bırak.
5. **Yemekhane:** Aynı oyun ve aynı karo ölçeğiyle, hafif yukarıdan görülen özgün piksel sanat yurt yemekhanesi. Uzun servis tezgâhı, duvarda yazısız yuvarlak saat, dört uzun masa, tepsi rafı, sıra için boş koridor. Sıcak krem ve petrol yeşili tonlar. İnsan, yazı ve logo olmasın. 16:9 yatay kadraj.
6. **Çamaşır odası:** Aynı ölçekte, yan yana dört çamaşır makinesi, birkaç kurutma askısı, küçük bir bekleme bankı ve kapı. Makinelerin düğmeleri yalnız sade simgelerle gösterilsin, yazı olmasın. Soluk mavi ve kiremit vurgular. İnsan olmasın.
7. **Yurt önü ve metro girişi:** Sabah ışığında yurt binasının önü, kaldırımda otobüs durağı direği, uzakta yazısız bir metro girişi. Aynı palet ve kamera yüksekliği. İnsan, yazı, marka ve gerçek hat haritası olmasın.
8. **Portreler:** Karakter referansındaki iki ana karakter için 96 × 96 piksel portreler: nötr, meraklı, şaşkın, gülümseyen. Aynı saç, göz, ten ve giysi. Düz zemin, yazısız.

## Üretim sonrası kontrol

Kare sayısı ve ölçüleri tek tek kontrol edilir; kareler ortak ızgaraya oturtulur; ayak kayması düzeltilir; arka plan ve ön plan ayrılır; çarpışma sınırları Godot'da elle tanımlanır. Sayılar, kartlar, yön okları ve tablolar görsele değil koda çizilir. Üretilen görseller bilimsel veri ya da gerçek harita sayılmaz.

## Kayıt tablosu

| Dosya | Araç ve sürüm | Komut no | Referans | Kullanım koşulları | Öğrenci düzenlemesi | Tarih |
|---|---|---|---|---|---|---|
| (henüz yok) | | | | | | |
