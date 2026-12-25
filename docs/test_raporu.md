# Test raporu ve kabul listesi

Tarih: 16 Aralık 2026 · Sürüm 0.1.0 · Godot 4.7.2 stable (Windows 11, Intel UHD 630, Compatibility/OpenGL 3.3)

## 1. Otomatik testler

Komut: `Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/test_runner.tscn`
Sonuç: **51 geçti, 0 kaldı** (çıkış kodu 0; 16.12.2026 ikinci çalıştırma, araştırma tasarımı eklemeleriyle).

| Test | Beklenen | Gerçekleşen | Durum |
|---|---|---|---|
| Öykü ve oda verileri denetimi | Kırık bağlantı, çıkmaz düğüm, geçersiz bayrak, eksik köken etiketi yok | Hata yok | Geçti |
| Nesne düğüm seçimi (5 test) | İlk bakış / ikinci bakış / bayrağa bağlı tekrar / S01 gözlem hatırlama | Hepsi doğru | Geçti |
| Kız karakter, 40 rastgele oyun | Her oyun kayıt noktasından bölüm kapısına ulaşır, ikinci gün başlar, iki arkadaş bayrağı farklı | 40/40 | Geçti |
| Erkek karakter, 40 rastgele oyun | Aynı | 40/40 | Geçti |
| Seçenek kapsamı | Bütün öykü seçeneklerinin her biri en az bir kez seçilir | 27 seçim yolunun hepsi | Geçti |
| S05 girişinde kaydet → belleği boz → yükle → devam (10 oyun) | Arkadaş seçimi ve karakter korunur, bölüm tamamlanır | 10/10 | Geçti |
| Kayıt yaz / yükle | Karakter ve bayraklar geri gelir | Doğru | Geçti |
| Bozuk kayıt | Fark edilir; yedekten dönülür | Doğru | Geçti |
| Geçersiz sürüm / karakter | Reddedilir | Doğru | Geçti |
| Araştırma kapalı | Kod üretilmez, dosya oluşmaz | Klasör boş | Geçti |
| Kod üretimi | `GY-` + 4 karakter, kişisel bilgi yok, tekrar yok | Doğru | Geçti |
| A→B ve B→A sırası | Ön/son formlar doğru | Doğru | Geçti |
| Sıfır puan / eksik yanıt | Tüm maddeler 0 → toplam 0; eksik maddede toplam hesaplanmaz; yanıtsız madde puansız | Doğru | Geçti |
| 0–2 dışı puan | Reddedilir | Reddedildi | Geçti |
| CSV | İstenen 8 alan; sıfır "0", eksik boş + kod; dosya yazılır | Doğru | Geçti |
| CSV formül enjeksiyonu, tırnak, satır sonu, boş değer (5 test) | `= + - @` başına `'`; tırnaklar ikilenir | Doğru | Geçti |
| Tüm verileri silme | Oturumlar silinir | Doğru | Geçti |
| Oyun içi ölçüler (4 test) | Kapalıyken yazılmaz; kart denemeleri doğru sayılır; kodla eşleşir; ayrı CSV; kavram puanına eklenmez | Doğru | Geçti |
| Grup ve kör puanlama (5 test) | Grup yalnız deney/kontrol; kör tabloda kod, grup, ön/son yok; anahtar ayrı; formül enjeksiyonu etkisiz; oyun CSV'sinde grup | Doğru | Geçti |
| Arayüz duman testi (8 test) | Ana menü, S01, giriş konuşması, Yol Defteri, valiz paneli, kart paneli, etkinliğin 5 adımı, ölçme ve ayarlar ekranları hatasız açılır | Hata yok | Geçti |

Not: Rastgele oyun botu diyalogları veri düzeyinde yürütür (yürüme ve çarpışma test edilmez). Kart karşılaşmalarında yalnız kabul edilen seçenekleri seçer.

## 2. Görsel kontrol (ekran görüntüleri)

Komut: `tests/screenshots.tscn` (pencereli). 1280 × 720 pencerede ana menü, karakter seçimi, S01–S07 (giriş konuşmasıyla ve konuşmasız), valiz paneli, kart paneli, Yol Defteri, bölüm sonu, İki Yerde Birden adım 1–3, ölçme ve ayarlar ekranları incelendi.

Bulunup düzeltilen sorunlar: sahne başlığının harf harf alt alta dökülmesi; tablo hücrelerinin ve yan yana düğmelerin sıfır genişliğe düşmesi; ekran kenarında kesilen çıkış yazısı; S07'de üst üste binen iki etiket; gereğinden yüksek konuşma paneli.

Sürüm 0.2.0 (23.12.2026): piksel sanat ve yeni mekânlar sonrası testler 64/64 geçti. Eklenen testler: her alt mekâna rastgele oynanışta girilmesi, mekânın kayda yazılıp geri yüklenmesi, sahneyle uyuşmayan mekânın kayıttan atılması, karakter karelerinin 16 × 24 ve portrenin 24 × 24 olması, bütün eşya stillerinin çizilebilmesi, her etkileşim nesnesinin görünen adı olması, eşyalar üzerinde yazı olmaması, otogar → cadde ve oda ↔ koridor geçişleri. Eşya etiketleri kaldırıldığı için eski S03 etiket çakışması da ortadan kalktı.

Sürüm 0.3.0 (25.12.2026): köy (S08) ve şehir mahallesi (S09) günleri ile Etki Haritası eklendikten sonra testler 70/70 geçti. Rastgele oynanış botu artık bölümü dördüncü günde bitiriyor ve her oyunda Etki Haritası'nın hem köy hem şehir tarafının dolu olduğunu denetliyor. Eklenen testler: etkinin bir kez eklenip kayıtta saklanması; ninenin telefon kararının S09'daki aramayı, hasat kararının derneği değiştirmesi; köyde ve şehirde hem olumlu hem olumsuz etki bulunması; bölüm sonu yansımasının üretilmesi; etkileşim kimliklerinin sahneler arasında çakışmaması (bu test S08 ve S09'da üç gerçek çakışmayı yakaladı ve düzeltildi). Otogarda mekân adı artık sahne başlığının altında, sol üstte gösteriliyor; seçili nesnenin adı oyuncunun başına binecekse nesnenin altına alınıyor.

## 3. Kabul listesi (rehber bölüm 10)

| Madde | Durum | Kanıt / not |
|---|---|---|
| İki karakter de kayıt noktasından bölüm kapısına ulaşabiliyor; her seçenek en az bir kez denenmiş | ✓ | Otomatik: 80 oyun + kapsam testi |
| Altı öğrenci doğru sayıda görünüyor | ✓ | S02, S04, S06 ekran görüntüleri: oyuncu + 5 oda arkadaşı |
| Kitap ve kıyafet seçimleri farklı sabah etkileşimleri doğuruyor | ✓ | S06 `intro_pack` ve `suitcase` dalları `packed_first` bayrağına göre |
| S02'deki arkadaş seçimi S05'te, kaydet ve devam sonrasında da doğru | ✓ | Otomatik kayıt-yükleme testi |
| Her diyalog yolu kapanıyor | ✓ | Veri denetimi + 80 oyun |
| Hızlı Enter basışı seçimi atlamıyor | Tasarımla önlendi, elle denenmedi | Seçenekler metin bittikten 0,25 sn sonra ve tuş bırakıldıktan sonra etkinleşiyor |
| Defterden dönünce oyuncu aynı yerde | ✓ (tasarım) | Defter oda sahnesini kaldırmıyor |
| Öyküde küçük şehir korunmuş; köy verileri yalnız ayrı etkinlikte; son cümleden sonra yeni olay yok | ✓ | S01 metni; kurgusal veri yalnız `data/activities`; `chapter_end` sonrası bitiş ekranı |
| Yardım istemese bile coğrafya puanı değişmiyor; sıra yorumu ile son test ayrı | ✓ | Oyun içi seçimler yalnız `helped_log`'a yazılıyor; puan yalnız öğretmenin son ölçüm puanı |
| Araştırma kapalıyken dosya oluşmuyor; eksik ve sıfır ayrılıyor; iki sıra denenmiş | ✓ | Otomatik testler |
| 1280 × 720 ve 1366 × 768'de taşma yok; çevrim dışı | Kısmen | 1280 × 720 görüntülerle kontrol edildi. 1366 × 768 ayrıca denenmedi (oran korunarak ölçeklendiği için aynı yerleşim beklenir). Ağ kodu yok. |
| En az iki uçtan uca deneme kaydı | Kısmen | 80 otomatik uçtan uca oyun var; **insanla oynanmış deneme kaydı yok** |
| Öğrenci bir diyaloğu ve bir seçim sonucunu ana kodu değiştirmeden güncelleyebiliyor | ✓ | README'deki örnek; değişiklik açılışta denetleniyor |

## 4. Yapılmayan testler

- Gerçek öğrencilerle oynanış ve sesli düşünme oturumu.
- Oyun kolu ile deneme.
- Windows `.exe` paketi (dışa aktarma şablonu kurulu değil).
- A/B formlarının pilotu ve iki değerlendirici uyumu.
