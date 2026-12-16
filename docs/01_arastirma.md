# Göç Yolu · Araştırma dosyası (ön inceleme)

Hazırlanma: 16 Aralık 2026 · Sürüm 0.1 · Hazırlayan: Claude (yapay zekâ destekli taslak; danışman öğretmen ve öğrenciler tarafından kontrol edilmelidir)

> Bu dosya oyunu yapmadan önce yapılan araştırmanın kaydıdır. Kaynakların erişim düzeyi her satırda yazılıdır. "Özet" yazan kaynaklarda tam metin okunmamıştır; raporda kullanılmadan önce tam metin açılıp sayfa numarasıyla doğrulanmalıdır. Uydurma ya da doğrulanmamış kaynak, ÜYZ Rehberi'ne göre farkında olmadan yapılsa bile ihlal sayılır.

## 1. Resmî çağrının oyunu etkileyen maddeleri

Kaynak: `Desktop\2204-b tübitak denetim aracı\TÜBİTAK\resmi-2026-2027\2204_B_cagri_metni_2026-2027_web.pdf` (16 sayfa, tam metin okundu). Takvim bilgisi: aynı klasördeki `bilgi-tabani\01-resmi-kurallar.md` (son doğrulama 31 Ekim 2026; resmî sayfadan yeniden teyit edilmeli).

| Madde (sayfa) | Ne diyor | Projeye etkisi |
|---|---|---|
| Takvim | Başvuru açılışı 21 Ekim 2026; son başvuru **10 Şubat 2027, 17:30** (TYBS, danışman yapar) | Ölçme verisi izinler alındıktan sonra, bu tarihten önce toplanıp çözümlenmeli. |
| Ana alanlar (s. 4) | Coğrafya ana alanlardan biri | Öneri: Ana alan **Coğrafya**, tematik alan **Göç ve Uyum** (alternatif: Oyun ve Oyunlaştırma). Karar danışmanın. |
| 4.1.6 (s. 7) | Proje öğrencilerin özgün düşüncesinden kaynaklanmalı ve **tamamlanmış** olmalı; fikir aşamasındaki/devam eden proje başvuramaz | Prototip tek başına yetmez: ön-son ölçüm uygulanmış ve sonuçları yazılmış olmalı. Öykü metni öğrencilerden gelir (`göçyolu hikaye.docx`). |
| 4.1.10 (s. 8) | Proje adı ve raporda kurum, kuruluş, firma ya da marka öne çıkarılamaz | **Risk:** Oyunda "Hacettepe Üniversitesi" adı geçiyor (öğrenci metni ve rehber gereği korundu). Adın raporda ve ekran görüntülerinde öne çıkarılıp çıkarılmayacağı danışmanla karara bağlanmalı. Ad `data/rooms/S07.json` içindeki `campus_name` alanından tek satırla değiştirilebilir. |
| 4.2.4 (s. 8) | Rapor şablona uygun; özet 150–250 kelime; rapor 2–20 sayfa | Rapor taslağı bu sınırlara göre yazılmalı. |
| 4.2.7 (s. 9) | Hedef kitle MEB kurumlarının paydaşlarıysa **MEB Araştırma Uygulama İzni** gerekir | Araştırma modu varsayılan olarak kapalı; izin gelmeden gerçek öğrenci verisi toplanmaz. |
| 4.2.8 (s. 9) | Veri toplama aracı kullanılıyorsa gönüllü katılım ve veli onamı gerekir | İzin kontrol listesi öğretmen paketinde (`docs/ogretmen_paketi/izin_kontrol_listesi.md`). |

Diğer resmî belgeler (aynı klasör): `on_degerlendirme_kriterleri_2025_web.pdf` (problem 20, yöntem 20, yaratıcılık-etki 30, sonuç-tartışma 30; etik ihlali eleme nedeni), `sergi_kriterleri_2025_web.pdf`, `UYZ_Rehberi_v03_TR.pdf` ve `resmi-uyz-v04\UYZ_Rehberi_v04_TR.pdf` (yapay zekâ kullanım beyanı zorunlu), `proje_yazma_sablonu_2026-2027.docx`, `ortaokul_proje_rehberi_2027.pdf` (tematik alanlarda "Göç ve Uyum", "Oyun ve Oyunlaştırma", "Dijital Oyun Tasarımı" var; Coğrafya notlarında izin/onam ve kullanılan yazılım sürümünün yazılması istenir).

## 2. Bilgisayarda bulunan ilgili dosyalar (kaynak tablosu)

Tarama: 16 Aralık 2026. Taranan yerler: `Desktop\2026-2027 … TÜBİTAK 2204 PROJELERİ` ve alt klasörleri, `Desktop`, `Documents`, `Downloads`. Arama sözcükleri: 2204, TÜBİTAK/TUBITAK, göç, goc, hikaye, Alankent. **Hiçbir dosya değiştirilmedi ya da taşınmadı.**

| Kaynak | Erişim düzeyi | Yaş grubu ve yöntem | Doğrulanmış bulgu | Sınırlılık | Oyunda değişecek karar |
|---|---|---|---|---|---|
| `Downloads\göçyolu hikaye.docx` (öğrenci öyküsü, 16.12.2026 13:42) | Tam okundu | Öğrenci yazımı | Karakter özellikleri, büyük şehir gözlemleri, A yurt yolu ve B okul günü olayları | Yalnız ilk iki gün yazılmış | Öykü tamamen bu metne dayandı; rehberdeki öyküyle çelişki yok. Sahneler S01–S07, köken etiketi `ogrenci_olayi`. |
| `Downloads\Goc_Yolu_LLM_Tasarim_Rehberi.md` | Tam okundu | Tasarım rehberi | Öğrenme hedefleri K1–K5, sahne planı, ölçme tasarımı | Rehber, öğrenci metnini önceler | Uygulamanın ana planı. |
| Çağrı metni 2026-2027 (yukarıda) | Tam okundu | Resmî kural | Bk. bölüm 1 | — | Araştırma modu, izinler, 4.1.10 riski |
| `2204-b tübitak denetim aracı\bilgi-tabani\01–09*.md` | Tam okundu | Danışmanın derlediği bilgi tabanı | Takvim, puan ağırlıkları, alanlara göre bölgeye kalma oranları (2023: Coğrafya %10,4; Oyun ve Oyunlaştırma %8,9; Dijital Oyun Tasarımı %15,5) | İkincil derleme; oranlar neden-sonuç göstermez | Oyun ve Oyunlaştırma kalabalık bir alan: farkı ölçme tasarımı yaratmalı. |
| `2204-b tübitak denetim aracı\korpus\projeler.jsonl` | Tam tarandı (betikle) | 2017–2023 TÜBİTAK özet kitapçıklarından derlenmiş 22.843 adet 2204-B kaydı | Başlığında "göç" geçen 97 kayıt (66 başvuru, 31 bölge) | Yalnız özetler; 2023 kayıtlarının çoğu yalnız başlık | Bk. bölüm 4. |
| `[danışman evrak klasörü]\TUBİTAK 4204\ALANKENT GÖÇ ÖRNEĞİ\ALANKENT GÖÇ TUBİTAK PROJESİ.pdf` | Tam okundu | 4204 projesi, köy ölçeğinde göç (fındık bölgesi) | Göç tanımları Doğanay (2014, s. 193) ve Şahin (2015, s. 103)'ten alıntılanmış | 4204, 2204-B değildir | K1 tanımı için bu iki ders kitabının **asıl** sayfaları açılıp alıntı doğrulanmalı. |
| Aynı klasörde göç anketi (.docx), `2025-2026 ALANKENT ÇPAL\2204\nüfus_göç_verileri.docx`, veli izin görselleri | Adları ve içerik başlıkları görüldü | Okul projesi evrakı | — | Kişisel veri içerebilir; kopyalanmadı | Veli izin örneği yalnız biçim için referans alındı. |
| `Downloads\2204B_Arastirma_Evraklari.pdf` (Kelime Köprüsü izin paketi şablonu, 06.11.2026) | Kısmen okundu | İzin evrakı şablonu | EK-1…EK-5 yapısı | Başka projeye ait | İzin kontrol listesi bu yapıya göre yazıldı. |
| `Downloads\2204B_Ogrenci_Arastirma_Formlari.docx` | Adı ve başlıkları görüldü | Form şablonu | — | Başka projeye ait | — |
| Kardeş proje klasörleri 01–08 (aynı ana klasör) | Klasör yapısı görüldü | Önceki 2204-B hazırlıkları | Standart klasör düzeni (Akademik … Denetim) | — | Bu proje ayrı klasörde: `09_GOC_YOLU - Goc Kavrami Oyunu`. |
| Hesap/şifre dosyaları (2 dosya) | **Bilerek açılmadı** | Şifre dosyası | — | — | — |

## 3. Alanyazın (en az beş akademik kaynak)

Erişim düzeyi: "Özet" = arama sonucu ve kurum sayfasındaki özet okundu, tam metin bu oturumda okunmadı.

| Kaynak | Erişim düzeyi | Yaş grubu ve yöntem | Doğrulanmış bulgu | Sınırlılık | Oyunda değişecek karar |
|---|---|---|---|---|---|
| Clark, D. B., Tanner-Smith, E. E. ve Killingsworth, S. S. (2016). Digital games, design, and learning: A systematic review and meta-analysis. *Review of Educational Research, 86*(1), 79–122. https://pmc.ncbi.nlm.nih.gov/articles/PMC4748544 | Özet (açık erişim tam metin var) | K-16, meta-analiz | Dijital oyun koşulları oyunsuz karşılaştırmalara göre orta-küçük bir üstünlük gösterdi (g ≈ 0,33); geliştirilmiş oyun tasarımları da standart sürümlere göre üstün bulundu (g ≈ 0,34) | Etki büyüklükleri çok farklı çalışmaların ortalaması | Oyunun "kendiliğinden öğrettiği" iddia edilmeyecek. Geri bildirimli kartlar, Yol Defteri yansıtması ve öğretmenle yürütülen ayrı etkinlik eklendi. |
| Shute, V. J. — oyun içi "gizli ölçme" (stealth assessment) ve kanıt merkezli tasarım çalışmaları. https://myweb.fsu.edu/vshute/pdf/GBA.pdf | Özet | Ortaokul/lise, tasarım çerçevesi | Oyun içi davranış kanıt olarak kullanılabilir ama önce hangi davranışın hangi beceriye kanıt olduğu tanımlanmalı | Belgenin tam künyesi (yıl, yayın) PDF açılıp yazılmalı | Bu sürümde oyun içi seçimler **puanlanmıyor**; yalnız "yardımla yapılan görev" kaydına düşüyor. Puan bağımsız son ölçümden geliyor. |
| Tıkman, F., Yıldırım, G. ve Şentürk, M. Göç metaforuna yolculuk. *Kilis 7 Aralık Üniversitesi Sosyal Bilimler Dergisi, 7*(14), 104–126. DOI: 10.31834/kilissbd.349853 | Özet | 4–7. sınıf, 200 öğrenci, olgubilim (metafor) | Öğrencilerin göç kavramına ilişkin metaforları inceleniyor (bulguların ayrıntısı tam metinden alınmalı) | Yazar adlarının yazımı ve yıl tam metinden doğrulanmalı | Öykü göçü yalnız acı olarak değil, eğitim fırsatı + uyum güçlüğü olarak birlikte gösteriyor. |
| Ozan ve Öztürk-Demirbaş (2024). 7. sınıf öğrencilerinin göç teması bağlamında yer duygusu. https://dergipark.org.tr/en/download/article-file/3629456 | Özet | 7. sınıf, nitel | Göç temasında öğrencilerin yere bağlılık ve yer duygusu ifadeleri inceleniyor | Tam künye doğrulanmalı | S01'de "ağaç arama", S02'de memleketten getirilen eşyalar gibi yer duygusu anları korunmalı. |
| Yel ve Çetin (2023). Öğrencilerin "mülteci" kavramına ilişkin kelime ilişkilendirmeleri. https://dergipark.org.tr/en/download/article-file/3004502 | Özet | Ortaokul, kelime ilişkilendirme testi | Öğrencilerin "mülteci" kavramına ilişkin çağrışımları inceleniyor (bulguların ayrıntısı tam metinden alınmalı) | Tam künye doğrulanmalı | K1 "göç" ile "günlük hareket"i ayırıyor; iç göç örneği (eğitim için şehir değiştirme) bilerek seçildi. |
| Pamukkale Üniversitesi deposunda 2020 tarihli, 275 ortaöğretim öğrencisiyle göç türleri kelime ilişkilendirme çalışması. https://gcris.pau.edu.tr/bitstream/11499/45020/1/document%20%282%29.pdf | Özet | 275 öğrenci, kelime ilişkilendirme | Öğrencilerin göç türlerine ilişkin çağrışımları inceleniyor | **Yazar ve dergi bilgisi doğrulanmadı**; raporda kullanmadan önce açılmalı | K2 (neden-sonuç) ve K5 (gözlem-genelleme) sorularının gerekçesi. |
| 8. sınıf öğrencilerinin beyin göçü algısı (YÖK Açık Bilim, yüksek lisans tezi). https://acikbilim.yok.gov.tr/handle/20.500.12812/351038 | Özet | 8. sınıf | Beyin göçü algısı inceleniyor | **Yazar adı doğrulanmadı** | Yalnız arka plan; oyuna doğrudan etkisi yok. |
| Ellis, C. — mülteci konusunun sınıfta öğretimi. *JoTTER* 8. https://jotter.educ.cam.ac.uk/volume8/041-068-ellisc/041-068-ellisc.pdf | Özet | Öğretmen adayı eylem araştırması | Göç konusunda empati ile kavram öğretiminin dengelenmesi tartışılıyor | Bağlam İngiltere | Oyunda öğrenciyi "kurban" ya da "kahraman" yapan dil kullanılmadı. |

Aranan ama doğrulanamayan: Karaman BİLSEM "KUR-BO" adlı bir oyun projesi (arama sonucu açılmadı, **kullanılmadı**); "Skolyol" (kontrol edilmedi).

## 4. 2204-B örnekleri (en az üç doğrulanabilir proje)

Erişim düzeyi: TÜBİTAK bölge sergisi proje özet kitapçıklarından derlenmiş yerel korpus (`korpus\projeler.jsonl`), yalnız özet.

| Proje (yıl, aşama, alan) | Yöntem (özetten) | Bu projeye dersi |
|---|---|---|
| Mevsimlik Tarım Göçü Yapan Ailelerin Demografik Analizi: Sümer Köyü Örneği (2019, bölge, Coğrafya) | 50 aile ile anket ve görüşme | Göç veren kırsal yer etkisi gerçek bir konu; oyunda kırsal sahne öğrenci anlatısı gelmeden eklenmedi, kurgusal veri ayrı etkinlikte tutuldu. |
| Mahalleler Arası Göçün Sebepleri (Turhal) (2020, bölge, Coğrafya / Göç ve Uyum) | 11 soruluk anket | Çoğu göç projesi göç edenleri betimliyor; bizim proje kavram öğrenimini ölçüyor. |
| Göç ve Empati (2020, bölge, Değerler Eğitimi) | 40 kişilik deney grubu, 5'li Likert empati ön-son | Ön-son ölçüm 2204-B'de kabul gören bir desen. |
| İç Göç Yaşamış Olan Öğrencilerin Okula Uyum Sürecinde Yaşadıkları Zorluklar (2021, bölge, Değerler) | 20 öğrenci ile görüşme | İç göç ve okula uyum, öykünün konusu ile örtüşüyor. |
| Bir Hikâyeyle Bir Düşünce Değişir: 7. sınıf öğrencilerinin mülteci çocuklarla ilgili sosyal kabul düzeyleri (2021, bölge, Değerler / Göç ve Uyum) | Çocuk kitabı (öykü) ile ölçme | **Öyküyle göç anlatımı daha önce yapılmış.** Yenilik iddiası buna göre sınırlandı. |
| Bir Ülke Bir Hikâye: ülkemize göç etmiş yabancı uyruklu çocukların iç dünyalarının dijital hikâyeleştirilmesi (2023, bölge, Değerler / Göç ve Uyum) | Dijital hikâye üretimi | Dijital öykü + göç de daha önce yapılmış. |
| CoğrafyaMix Oyunu ile Coğrafya Öğretimi (2022, bölge, Coğrafya) | 62 kartlık oyun; kontrol gruplu yarı deneysel; 16 deney / 17 kontrol, 7. sınıf, 20 soruluk test | Kontrol grubu ve küçük örneklem sınırlılığı raporda açıkça yazılmalı. |
| Oyunla Öğrenme … İklimler Konusu … Basılı ve Dijital Materyaller (2023, bölge) | 47 deney / 37 kontrol, 6. sınıf, ön-son test | Oyun projelerinde ölçme deseni beklenen standart. |
| Ne Nerede Türkiye? Oyun ile Coğrafya Eğitimi (2023, bölge, Oyun ve Oyunlaştırma) | Kart oyunu | Coğrafya oyunları çoğunlukla yer bilgisi öğretiyor. |
| Dijital Çağda Fiziksel Göçten Dijital Göçe (2021, bölge, Coğrafya) | Kavramsal inceleme | — |

**2204-A olduğu için sayılmayan:** "Kırsaldan Kente/Kentten Kente İç Göçü ve Hemşehricilik" (2020), "Göç Yolunda Çocuk Olmak" (2020).

## 5. Kaynakların değiştirdiği kararlar

1. **Oyun tek başına yetmez (Clark vd., 2016).** Oyuna geri bildirimli kart eşleştirme, Yol Defteri ve öğretmenle yürütülen "İki Yerde Birden" etkinliği eklendi; raporda "oyun öğretir" yerine "oyun + etkinlik paketi" denenecek.
2. **Oyun içi seçimler puan değildir (Shute; rehber bölüm 7).** Seçimler ayrı "yardımla yapılan görev" kaydına yazılıyor; kavram puanı yalnız bağımsız son ölçümden geliyor; otomatik anahtar kelime puanlaması yok.
3. **Öykü ve dijital öykü ile göç anlatımı 2204-B'de zaten var (2021 ve 2023 bölge projeleri).** "İlk ve tek" iddiası yapılmayacak. Projenin farkı: iç göçün hem göç veren hem göç alan yerdeki etkilerini kavram düzeyinde (K1–K5) ve iki formlu ön-son ölçümle incelemesi.
4. **Kavram çalışmaları öğrencilerin göçü nasıl çağrıştırdığını inceliyor (Yel ve Çetin, 2023; metafor ve kelime ilişkilendirme çalışmaları).** Bulgular tam metinden doğrulanana kadar bu kararın dayanağı rehberdeki K1 hedefidir. K1 göç ile günlük hareketi ayırıyor; S06'da "yerleşmek" ve "her sabah gitmek" kartları karşılaştırılıyor.
5. **Coğrafya oyun projeleri kontrol gruplu ön-son test kullanıyor (CoğrafyaMix, İklimler).** Formlar A/B dengeli sırayla uygulanacak; kontrol grubu kurulup kurulmayacağı açık soru olarak bırakıldı.
6. **Çağrı 4.1.10.** Kampüs adı veriden değiştirilebilir yapıldı; karar danışmanda.

## 6. Araştırma boşluğu (temkinli)

Taranan 2017–2023 2204-B özetlerinde göç projeleri çoğunlukla göç edenlerin sorunlarını anket ve görüşmeyle betimliyor; öyküyle anlatan projeler ise sosyal kabul ve empatiyi ölçüyor. **Taranan korpusta**, iç göçü (eğitim için şehir değiştirme) öğrenci yazımı bir dijital öyküyle canlandırıp "göç / günlük hareket", "neden / sonuç", "gözlem / genelleme" ayrımlarını ön-son ölçümle inceleyen bir proje bulunamadı. Bu, böyle bir projenin hiç yapılmadığı anlamına gelmez; 2024–2026 kayıtları korpusta yoktur.

## 7. Açık sorular (danışman ve öğrencilerle karar verilecek)

**16.12.2026 kararları:** (1) Üniversite adı şimdilik oyunda kalıyor; rapor ve afiş önerisi `02_arastirma_tasarimi.md` §11'de. (2) Ana alan Coğrafya, tematik alan Göç ve Uyum. (3) Örneklem, kontrol grubu ve izin takvimi `02_arastirma_tasarimi.md` içinde tasarlandı. Aşağıdaki 5–7. sorular hâlâ açık.

1. "Hacettepe Üniversitesi" adı raporda ve sergide gösterilecek mi (Çağrı 4.1.10)? Oyunda kalabilir mi, yoksa "Büyük Şehir Üniversitesi" gibi genel bir ad mı kullanılmalı?
2. Ana alan Coğrafya mı, tematik alan "Göç ve Uyum" mu "Oyun ve Oyunlaştırma" mı?
3. Ölçme kaç öğrenciyle, hangi sınıf düzeyinde yapılacak? Kontrol grubu olacak mı?
4. MEB araştırma uygulama izni ne zaman başvurulacak? (Takvim 10 Şubat 2027'ye yetişmeli.)
5. A ve B formlarının benzer güçlükte olup olmadığı pilotla nasıl sınanacak? İki değerlendirici kim olacak?
6. Öğrencilerin öykünün devamını (gün 3 ve sonrası) yazması bekleniyor mu? Kırsal sahne öğrenci anlatısıyla mı gelecek?
7. Görseller: öğrenciler kendi piksel çizimlerini mi yapacak, yoksa görsel komutları başka bir araçla mı kullanılacak? (Yapay zekâ kullanım beyanı buna göre yazılır.)

## 8. Tarama kaydı

- Yerel tarama: 16.12.2026; PowerShell ve Python betikleriyle dosya adı ve içerik araması; PDF'ler `pdftotext -enc UTF-8` ile okundu; .docx dosyaları zip içinden okundu.
- Web taraması: 16.12.2026; aramalar: "göç kavramı ortaokul öğrencileri metafor", "migration education game meta-analysis", "stealth assessment evidence-centered design", "mülteci kavramı kelime ilişkilendirme", "beyin göçü 8. sınıf", "2204 göç oyun projesi".
- Hariç tutulanlar: 2204-A projeleri, şifre dosyaları, kişisel veri içerebilecek anket yanıtları.
