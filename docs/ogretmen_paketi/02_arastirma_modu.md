# Araştırma modu (öğretmen için)

- Varsayılan olarak **kapalıdır**. Kapalıyken ölçme ekranı yalnız alıştırmadır ve hiçbir dosya oluşturulmaz (otomatik testle doğrulandı).
- Açmak için ana menü > **Öğretmen ekranı** > PIN > "Araştırma kaydı" kutusu. İlk girişte PIN belirlenir; PIN bilgisayarda özet (SHA-256) olarak saklanır.
- **Açmadan önce:** MEB araştırma uygulama izni, veli onamı ve öğrencinin gönüllü katılım onayı alınmış olmalı (bk. `03_izin_kontrol_listesi.md`). Oyunu oynamak için araştırmaya katılmak gerekmez.
- Ön ölçümde öğrenci rastgele bir kod alır (ör. `GY-K7MP`). Ad, sınıf, okul sorulmaz. Kod–öğrenci eşleştirme listesi gerekiyorsa kâğıt üzerinde, kilitli dolapta öğretmende tutulur.
- Kayıt yeri: `%APPDATA%\Godot\app_userdata\Göç Yolu\arastirma\` (oturum başına bir JSON).
- **CSV dışa aktarma** yalnız öğretmen ekranından yapılır. Alanlar: `session_code, form, phase, item_id, response, rubric_score, missing_reason, build_version`. `=`, `+`, `-`, `@` ile başlayan hücreler elektronik tablonun formül olarak çalıştırmaması için başına `'` alır.
- Açık uçlu yanıtlar hiçbir çevrim içi hizmete ya da yapay zekâ modeline gönderilmez. Oyun tamamen çevrim dışıdır.
- "Tüm araştırma verilerini sil" düğmesi oturum dosyalarını kalıcı siler. Veriler izin koşullarında belirtilen süre (bilgi tabanına göre en az 5 yıl) saklanmalıdır; silmeden önce dışa aktarım yapın.
- **Oyun içi ölçüler:** Araştırma modu açıkken yeni oyunda öğrenciden ön ölçüm kodu istenir (kodsuz da oynanabilir). Süre, sahneler, kart denemeleri ve not sayıları oturum dosyasına yazılır; CSV dışa aktarımında ayrı `oyun_olculeri_*.csv` dosyası oluşur. Kavram puanına eklenmez.
- **Grup:** Öğretmen ekranında her oturumun grubu (deney/kontrol) işaretlenir.
- **Kör puanlama:** "Kör puanlama tablosu oluştur" iki dosya yazar: karıştırılmış, kodsuz, grupsuz ve ön/son bilgisi olmayan `kor_puanlama_*.csv` (değerlendiricilere verilir) ve `kor_puanlama_ANAHTAR_*.csv` (danışmanda kalır).
- Üç ayrı kayıt: (1) ön bilgi düzeyi = ön ölçüm, (2) oyun sırasında yardımla yapılan görevler = oyun kaydındaki `helped_log` (puana eklenmez), (3) bağımsız aktarım = son ölçüm. Raporda ayrı sunulur.
