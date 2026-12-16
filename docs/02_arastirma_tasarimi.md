# Göç Yolu · Araştırma tasarımı

Hazırlanma: 16 Aralık 2026 · Sürüm 0.1 · Danışman ve öğrencilerle birlikte gözden geçirilecek taslak.

**Verilen kararlar (16.12.2026):** Ana alan **Coğrafya**, tematik alan **Göç ve Uyum**. Oyundaki üniversite adı şimdilik kalıyor (rapor ve afiş için bk. §10).

Bu tasarım, bilgisayardaki `2204-b tübitak denetim aracı\bilgi-tabani\` belgelerine dayanır: ön değerlendirme ve sergi ölçütleri (`02`), izinler (`04`), sık hatalar (`06`), örnek raporlar (`08`) ve 2017–2023 bölge özetlerinin çözümlemesi (`09`).

## 1. Bölge kriterlerinden çıkan tasarım ilkeleri

| Ölçüt (ağırlık) | Bölgeye kalanların çoğu ne yapıyor | Bu projede ne yapılacak |
|---|---|---|
| Problem ve araştırma sorusu (ön 20 / bölge 15) | Özetlerin %58'i tanım cümlesiyle başlıyor; problem cümlesiyle başlayan yalnız %3,7 | Problem öğrencinin kendi gözleminden: "Arkadaşlarımız göç deyince yalnız ülke değiştirmeyi düşünüyor; okul için şehir değiştirmeyi, her sabah okula gitmekle karıştırıyor." Ölçülebilir hedefler H1–H4 (§2). |
| Yöntem (ön 20 / bölge 10) | Coğrafyada ön-son test %16, kontrol grubu %5 | **Kontrol gruplu, ön-son testli yarı deneysel desen**; dengelenmiş iki form; kör ve çift puanlama. |
| Yaratıcılık ve etki (ön 30 / bölge 15) | Göç + öykü/dijital öykü 2204-B'de yapılmış (2021, 2023) | Fark cümlesi: "Önceki çalışmalar öyküyle empati ve sosyal kabulü ölçtü; biz öğrencilerin yazdığı öyküden yapılan oyunla göç kavramının dört ayrımını (göç / günlük hareket, neden / sonuç, göç alan / göç veren yer, gözlem / genelleme) ölçtük." |
| Sonuç ve tartışma (ön 30 / bölge 20) | Özetlerin yalnız %22'si sayısal sonuçla bitiyor; istatistik testi %4–10 | Her hedefe bir bulgu tablosu; uygun test ve etki büyüklüğü; literatür (Clark vd., 2016) ile kıyas; sınırlılıklar. |
| Ürün çalışırlığı (sergi kriteri 11) | Yazılım özetlerinin ~%32'sinde performans testi var | Oyunun kendisi ölçülüyor: tamamlama oranı, süre, kart denemeleri, teknik hata sayısı, otomatik test sonuçları. |
| Sunum ve hâkimiyet (bölge **40**) | Rapor yetişkin diliyle yazılınca sergide çöküyor | Her işin sahibi öğrenci (§9); rapordaki her sayıyı öğrenci açıklayabilmeli. |
| Etik (elenme) | İzin eksikliği en sık elenme nedenlerinden | MEB izni **bu hafta** başvurulur; araştırma modu izin gelene kadar kapalı kalır. |

"İlk %5" listesinden hedeflenenler (bk. `09` §8): problemle başlayan özet, son cümlede sayısal sonuç, kontrol grubu, uygun test, ürün performansı, literatürle kıyas, sınırlılık, ne yapıldığını söyleyen başlık.

## 2. Araştırma sorusu, hedefler, hipotezler

**Araştırma sorusu:** Öğrencilerin yazdığı bir göç öyküsünden geliştirilen dijital oyunu oynayan 7. sınıf öğrencilerinin göç kavramına ilişkin puanları, aynı öyküyü basılı metin olarak okuyan öğrencilerin puanlarından farklı mıdır?

| Hedef | Ölçüt | Bulgu nerede |
|---|---|---|
| H1 | Oyunu oynayan grubun K1–K5 toplam puanı (0–10) ön ölçümden son ölçüme artar | Grup içi ön-son karşılaştırma |
| H2 | Oyun grubunun puan artışı, basılı öykü grubunun artışından büyüktür | Gruplar arası artış karşılaştırması |
| H3 | Oyun, ortaokul öğrencilerinin çoğu tarafından yardım almadan bir ders saatinde tamamlanır (hedef: katılımcıların en az %80'i, 40 dakikadan kısa) | Oyun içi ölçüler + gözlem formu |
| H4 | İki değerlendiricinin puanları tutarlıdır (hedef: tam uyum en az %80) | Kör çift puanlama |

**Hipotez (H2 için):** Oyun grubunun K1–K5 toplam puanındaki artış, karşılaştırma grubundan daha yüksek olacaktır. (Doğrulanmazsa bu da sonuçtur ve tartışılır.)

## 3. Desen

**Kontrol gruplu ön test-son test yarı deneysel desen.** Aynı okulda aynı sınıf düzeyinden iki şube; hangi şubenin oyun grubu olacağı **kura ile** belirlenir.

| Grup | Ön ölçüm | Uygulama (40 dk) | Ortak etkinlik (20 dk) | Son ölçüm |
|---|---|---|---|---|
| Deney (oyun) | Form A veya B | Göç Yolu S01–S07 bilgisayarda | İki Yerde Birden | Öbür form |
| Karşılaştırma | Form A veya B | Aynı öykünün basılı metni + aynı iki harita kartı sorusu kâğıtta (`ogretmen_paketi/07_karsilastirma_grubu_calisma_kagidi.md`) | İki Yerde Birden | Öbür form |

- **Neden "boş" kontrol değil de basılı öykü?** Böylece iki grup aynı öyküyü, aynı soruları ve aynı süreyi alır; aradaki fark yalnızca oyunun etkileşimli olmasıdır. Clark vd. (2016) oyun–oyunsuz karşılaştırmalarının bu biçimde yapılmasını anlamlı bulur.
- **Adalet:** Karşılaştırma grubu son ölçümden sonra oyunu oynar (veri toplanmaz).
- **Dengeleme:** Her grubun yarısı A→B, yarısı B→A sırasıyla ölçülür. Oyun sırayı dönüşümlü önerir.
- **Tekrar:** Ölçme iki formla iki kez yapılır; her yanıt iki değerlendiricice ayrı ayrı puanlanır. İsteğe bağlı: zaman kalırsa son ölçümden 2 hafta sonra kalıcılık ölçümü (ikinci dönem başı, 8 Şubat sonrası; rapora yetişmeyebilir, sergiye eklenebilir).

## 4. Örneklem

- **Evren:** Danışmanın görev yaptığı ildeki 7. sınıf öğrencileri. (Sınıf düzeyi, göç konusunun işlendiği düzeye göre danışmanca kesinleştirilir; oyun 11–14 yaş için yazıldı.)
- **Örneklem:** Bir okuldan iki şube, hedef **her grupta 25–30 öğrenci (toplam 50–60)**. Gerekçe: benzer 2204-B coğrafya oyun projeleri 16/17 (CoğrafyaMix, 2022) ve 47/37 (İklimler, 2023) öğrenciyle çalıştı. Bu boyutta yalnız büyük farklar güvenle görülebilir; bu raporda sınırlılık olarak yazılır.
- **Dahil etme:** Veli onamı ve öğrenci gönüllü onayı olanlar. Onamı olmayan öğrenciler etkinliğe katılır ama verisi kaydedilmez (araştırma kodu almaz).
- **Proje ekibindeki öğrenciler** katılımcı değildir.

## 5. Değişkenler

| Tür | Değişken |
|---|---|
| Bağımsız | Öğretim materyali: oyun / basılı öykü |
| Bağımlı | K1–K5 toplam puanı (0–10) ve madde puanları (0–2) |
| Kontrol edilen | Aynı öykü, aynı sorular, aynı süre (40 + 20 dk), aynı formlar, dengelenmiş form sırası, aynı uygulayıcı, aynı hafta |
| İzlenen (puana eklenmez) | Oyun süresi, tamamlama, kart denemeleri, "Henüz bilmiyorum" sayısı, kendi notu sayısı, teknik sorunlar |

## 6. Veri toplama araçları

1. **Form A ve Form B** (5 açık uçlu madde, K1–K5; `ogretmen_paketi/01_formlar_ve_puanlama.md`). Uygulama bilgisayarda, oyunun "Değerlendirme" ekranında, 15 dakika. Ad sorulmaz; rastgele kod (ör. `GY-K7MP`).
2. **Oyun içi ölçüler** (araştırma modu açıkken, kodla eşleşir): süre, gidilen sahne sayısı, kart denemeleri, ilk denemede kabul, "Henüz bilmiyorum", kendi notu. Öğretmen ekranından `oyun_olculeri_*.csv` olarak alınır. **Kavram puanına eklenmez.**
3. **Uygulama gözlem formu** (öğretmen doldurur; `ogretmen_paketi/08_uygulama_gozlem_formu.md`): başlama/bitiş saati, yardım istenen yer, teknik sorun.
4. **Oyunun otomatik testleri**: her sürümde 51 test (80 rastgele uçtan uca oyun dahil). Sürüm numarası CSV'de `build_version` alanında.

## 7. Puanlama ve güvenirlik

- Puanlama ölçütü 0–2 (rubrik). Boş yanıt, teknik kayıp ve ölçümden ayrılma sıfır sayılmaz, ayrı kodlanır; eksik formda toplam hesaplanmaz.
- **Kör puanlama:** Öğretmen ekranındaki "Kör puanlama tablosu oluştur" düğmesi, bütün yanıtları karıştırıp kod, grup ve ön/son bilgisini gizleyen bir tablo ile ayrı bir **anahtar** dosyası üretir. Değerlendiriciler yalnız tabloyu görür.
- **İki değerlendirici:** Danışman ve coğrafya/sosyal bilgiler alanından bir öğretmen, birbirinden bağımsız puanlar. Uyum: tam uyum yüzdesi ve Cohen kappa. Ayrılan yanıtlar konuşularak uzlaşılır; uzlaşma notları raporun ekine yazılır. Çözümlemede uzlaşılan puan kullanılır.
- Proje öğrencileri sınıf arkadaşlarının yanıtlarını puanlamaz (gizlilik). Öğrenciler kodlu, anonim tablo üzerinde çözümleme yapar.
- Pilot (izin geldikten sonra, ilk gün): 3–5 gönüllü öğrenciyle formlar okunur, anlaşılmayan sözcükler not edilir. Formda değişiklik gerekirse ana uygulamadan **önce** yapılır ve raporda yazılır.

## 8. Çözümleme

Araç: jamovi (ücretsiz; kullanılan sürüm raporda yazılır). Ham veri yalnız kodlu CSV'lerdir; yapay zekâ araçlarına verilmez.

| Hedef | Çözümleme |
|---|---|
| H1 | Her grupta ön ve son toplam puanın ortanca ve ortalaması (en küçük–en büyük ile); Wilcoxon işaretli sıralar testi; etki büyüklüğü r |
| H2 | Artış puanı (son − ön) iki grup arasında Mann-Whitney U testi; etki büyüklüğü r. Gruplar ön ölçümde de karşılaştırılır (başlangıç farkı var mı?) |
| H3 | Tamamlama yüzdesi, oyun süresinin ortancası ve aralığı, gözlem formundaki yardım/teknik sorun sayıları |
| H4 | Tam uyum yüzdesi, Cohen kappa |
| Madde düzeyi | K1–K5 için 0/1/2 dağılımı ön → son (tablo ve yığılmış çubuk grafik) |
| Form sırası | A→B ve B→A alt grupları ayrı gösterilir (formlar eşdeğer mi?) |

Kurallar: Test yapılmadan "anlamlı" sözcüğü kullanılmaz. Küçük örneklemde sonuç "bu grupta" diye yazılır; il ya da ülke geneline genellenmez. Yanıtsız madde sayısı her tabloda ayrı verilir.

## 9. Öğrencilerin görevleri (sergide 40 puan)

| İş | Kim | Kanıt |
|---|---|---|
| Öykü ve diyaloglar | Öğrenciler (öykü yazıldı) | `göçyolu hikaye.docx`, katkı günlüğü |
| Problem cümlesi, araştırma sorusu, hipotez | Öğrenciler, danışman yönlendirir | Toplantı notu |
| Yeni sahne/diyalog düzenleme | Öğrenciler (README'deki yöntemle, kod bilgisi gerekmez) | JSON değişiklikleri, katkı günlüğü |
| Uygulama günü düzeni, süre tutma | Öğrenciler | Gözlem formu |
| Puanlama | Danışman + ikinci öğretmen (öğrenciler değil) | Kör puanlama tabloları |
| Çözümleme ve grafikler | Öğrenciler (kodlu tablo üzerinde) | jamovi dosyası |
| Rapor ve afiş | Öğrenciler kendi cümleleriyle | Taslaklar, sürüm tarihleri |

Yapay zekâ ile yapılan kısımlar (oyun kodu, ilk taslak metinler) yapay zekâ beyanında açıkça yazılır (`ogretmen_paketi/06_yapay_zeka_beyani_ornegi.md`). Öğrenciler oyunun nasıl çalıştığını (öykü dosyası → oyun) sergide gösterebilmelidir.

## 10. Takvim (son başvuru 10 Şubat 2027, 17:30)

MEB 2026-2027 çalışma takvimi: birinci dönem **22 Ocak 2027**'de biter; yarıyıl tatili 25 Ocak – 5 Şubat; ikinci dönem 8 Şubat'ta başlar ([MEB duyurusu](https://www.meb.gov.tr/2026-2027-egitim-ogretim-yili-takvimi-aciklandi/haber/41057/tr)). Bu yüzden **bütün veri 22 Ocak'tan önce toplanmalıdır.** Takvim dar; izin başvurusu ilk iştir.

| Tarih | İş |
|---|---|
| 16–19 Aralık 2026 | Kararlar; formların son hâli; EK-1…EK-4 hazırlığı (`ogretmen_paketi/09_meb_izin_ek4_taslagi.md`); **MEB araştırma izni başvurusu** (danışman, e-Devlet) |
| 21 Aralık – izin gelene kadar | Okul ve şube seçimi; veli onam ve öğrenci formlarının dağıtılması; ikinci değerlendiricinin belirlenmesi; uygulama bilgisayarlarına oyunun kurulması ve denenmesi |
| İzin gelince (hedef en geç 8 Ocak 2027) | Pilot (3–5 öğrenci); araştırma modunu açma |
| 11–15 Ocak | Kura; ön ölçüm (15 dk); uygulama (40 dk) ve İki Yerde Birden (20 dk) |
| 18–21 Ocak | Son ölçüm (15 dk); karşılaştırma grubuna oyun |
| 22–29 Ocak | Kör puanlama (iki değerlendirici), uzlaşma |
| 29 Ocak – 4 Şubat | Çözümleme, tablolar, grafikler |
| 4–8 Şubat | Rapor (2–20 sayfa, özet 150–250 kelime), benzerlik kontrolü, yapay zekâ beyanı |
| **En geç 9 Şubat** | TYBS'ye başvuru (son günü beklemeden) |

**Risk:** İzin 15 Ocak'a kadar gelmezse veri dönem içinde toplanamaz. Bu durumda yalnızca ürün testleri (otomatik testler, ekip içi oynanış) ile rapor yazmak gerekir; bu, yöntem ve sonuç puanlarını belirgin düşürür ve "proje tamamlanmış olmalı" (Çağrı 4.1.6) koşulunu zorlar. Başvurunun bu hafta yapılması bu yüzden kritik.

## 11. Etik ve kurum adı

- MEB Araştırma Uygulama İzni, veli onamı, öğrenci gönüllü onayı (`ogretmen_paketi/03_izin_kontrol_listesi.md`). Ad, sınıf, okul hiçbir dosyada yok; kod–ad listesi kâğıtta ve kilitli.
- Veriler en az 5 yıl saklanır; yalnız proje ekibi görür.
- **Üniversite adı:** Oyunda öğrencinin öyküsündeki ad kalıyor. Çağrı 4.1.10 rapor ve başvuruda kurum öne çıkarmayı yasakladığı için **başlıkta, özette ve afiş başlıklarında ad kullanılmaması**, raporda "öğrencinin öyküsündeki bir üniversite" denmesi önerilir. Rapordaki ekran görüntülerinde tabela görünüyorsa, sergiden önce adın `campus_name` alanından genel bir adla değiştirilmesi danışmanla yeniden değerlendirilmeli.

## 12. Önerilen başlık (6–12 sözcük, değişken ve yöntem)

- "Öğrenci Öyküsünden Dijital Oyuna: Göç Yolu Oyununun Göç Kavramını Öğrenmeye Etkisi"
- "Göç Yolu: Öğrencilerin Yazdığı Öyküyle Tasarlanan Oyunun 7. Sınıflarda Göç Kavramı Öğrenimine Etkisi"

Başlığı öğrenciler seçmeli; ürün adı ticari marka gibi durmamalı.

## 13. Sınırlılıklar (rapora şimdiden)

Tek okul, iki şube; şubeler kurayla atanır ama öğrenciler tek tek rastgele atanmaz. Formların eşdeğerliği pilotla sınırlı olarak denenebilir. Ön ve son ölçüm arası kısa (yaklaşık bir hafta). Uygulayıcı, oyunun geliştirildiği ekibin danışmanıdır. Görseller geçicidir.
