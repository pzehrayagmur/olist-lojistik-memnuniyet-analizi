# Olist E-Ticaret Lojistik ve Müşteri Memnuniyeti Analizi

Bu proje, Brezilya'nın en büyük e-ticaret pazar yerlerinden biri olan **Olist**'in kamuya açık sipariş ve müşteri değerlendirme verilerini kullanarak **teslimat gecikmeleri ile müşteri memnuniyet puanları arasındaki ilişkiyi** inceleyen uçtan uca bir veri analizi ve iş zekası çalışmasıdır.

---

## Proje Amacı

E-ticaret operasyonlarında lojistik performansın müşteri deneyimi üzerindeki doğrudan etkisini ölçmek, gecikme kaynaklı memnuniyet kayıplarını tespit etmek ve eyalet bazlı teslimat darboğazlarını görünür kılarak karar vericilere aksiyon alınabilir içgörüler sunmaktır.

---

## Veri Seti ve Kaynak

* **Veri Seti:** Brazilian E-Commerce Public Dataset by Olist (Kaggle)
* **Kapsam:** 99.441 sipariş kaydı, müşteri konum bilgileri (`customer_state`) ve sipariş değerlendirme puanları (`review_score`)
* **Not:** Ham veri dosyaları yüksek boyutlu olduğu için depoya eklenmemiştir; veri modelleme ve sorgulama adımları paylaşılan `.sql` ve `.pbix` dosyaları üzerinden incelenebilir.

---

## Kullanılan Araçlar ve Teknolojiler

* **SQL (SQL Server / SSMS):** Veri temizleme, tablolar arası birleştirme (`JOIN`), teslimat süresi ve gecikme günü hesaplamaları, gecikme segmentasyonu ve özet metrik sorguları
* **Power BI Desktop:** Yıldız şema (Star Schema) veri modelleme, DAX ölçüleri (`Toplam Sipariş`, `Ortalama Puan`, `Gecikme Oranı`), dinamik dilimleyiciler (Slicers) ve çok sayfalı etkileşimli dashboard tasarımı

---

## Temel Bulgular ve KPI Özeti

* **Toplam Sipariş Sayısı:** `99.441`
* **Genel Ortalama Müşteri Puanı:** `4,09 / 5,00`
* **Genel Teslimat Gecikme Oranı:** `%7,87`
* **Gecikme – Memnuniyet İlişkisi:** Zamanında veya erken teslim edilen siparişlerde müşteri puanları yüksek seyrederken, teslimat gecikme süresi uzadıkça (`1-3 Gün`, `4-7 Gün`, `8+ Gün` segmentleri) ortalama değerlendirme puanlarında belirgin bir düşüş gözlemlenmiştir.
* **Bölgesel Farklılıklar:** Sipariş hacmi **SP (São Paulo)**, **RJ (Rio de Janeiro)** ve **MG (Minas Gerais)** eyaletlerinde yoğunlaşırken; lojistik mesafesi ve altyapı farkları nedeniyle bazı eyaletlerde gecikme oranlarının ülke ortalamasının oldukça üzerine çıktığı ve bu bölgelerde müşteri memnuniyetinin düştüğü tespit edilmiştir.

---

## Dashboard Yapısı

Rapor, kullanıcı dostu bir sayfa gezgini (`Page Navigator`) ile birbirine bağlanan iki ana sayfadan oluşmaktadır:

1. **Genel Bakış:**
   * Ana KPI kartları (`Ortalama Puan`, `Toplam Sipariş`, `Gecikme Oranı`)
   * Gecikme segmentlerine göre ortalama müşteri puanı dağılımı
   * Eyalet bazlı gecikme oranları ve `Gecikme Segmenti` etkileşimli filtresi
2. **Eyalet Detayı:**
   * Eyaletlere göre sipariş hacmi sıralaması
   * Eyalet kodu bazında **Sipariş Sayısı**, **Ortalama Puan** ve **Gecikme Oranı** karşılaştırma tablosu

---

## Depo İçeriği

* `analiz_sorgulari.sql` — Veri hazırlama, teslimat süresi hesaplama ve segmentasyon için kullanılan SQL sorguları
* `Olist_Egitim_Raporu.pbix` — Veri modeli, DAX ölçüleri ve iki sayfalı etkileşimli raporu içeren Power BI çalışma dosyası (Dosya boyutu nedeniyle sağ menüdeki **Releases > v1.0** bölümünden indirilebilir)
* `Olist_Egitim_Raporu.pdf` — Rapor sayfalarının sunum ve inceleme amaçlı statik PDF çıktısı
