-- SORGU 1: Toplam sipariş ve benzersiz müşteri sayımız kaç?
-- Neden yapıyoruz? Şirketin ölçeğini ve müşterilerin tekrar gelip gelmediğini ilk bakışta görmek için.
SELECT 
    COUNT(DISTINCT o.order_id) AS toplam_siparis_sayisi,
    COUNT(DISTINCT c.customer_unique_id) AS benzersiz_musteri_sayisi
FROM olist_orders_dataset o
JOIN olist_customers_dataset c ON o.customer_id = c.customer_id;


-- SORGU 2: Siparişlerin durum dağılımı nasıl? (Kaçı teslim edildi, kaçı iptal?)
-- Neden yapıyoruz? İptal ve teslim edilemeyen siparişlerin oranını yakalamak için.
SELECT 
    order_status AS siparis_durumu,
    COUNT(*) AS siparis_adedi,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM olist_orders_dataset) AS DECIMAL(5,2)) AS yuzde_orani
FROM olist_orders_dataset
GROUP BY order_status
ORDER BY siparis_adedi DESC;

USE EticaretProjesi;

-- SORGU 3: Kategori bazında iptal / teslim edilememe (sorunlu sipariş) oranı
SELECT 
    COALESCE(t.column2, p.product_category_name, 'unknown') AS kategori,
    COUNT(DISTINCT o.order_id) AS toplam_siparis,
    SUM(CASE WHEN o.order_status IN ('canceled', 'unavailable') THEN 1 ELSE 0 END) AS sorunlu_siparis,
    CAST(
        SUM(CASE WHEN o.order_status IN ('canceled', 'unavailable') THEN 1 ELSE 0 END) * 100.0 
        / NULLIF(COUNT(DISTINCT o.order_id), 0) 
        AS DECIMAL(5,2)
    ) AS sorun_orani_yuzde
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi ON o.order_id = oi.order_id
JOIN olist_products_dataset p ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation t ON p.product_category_name = t.column1
GROUP BY COALESCE(t.column2, p.product_category_name, 'unknown')
HAVING COUNT(DISTINCT o.order_id) >= 100
ORDER BY sorun_orani_yuzde DESC;


-- SORGU 4: Müşteri puanlarının (1-5 yıldız) dağılımı
SELECT 
    review_score AS puan,
    COUNT(*) AS degerlendirme_sayisi,
    CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM olist_order_reviews_dataset) AS DECIMAL(5,2)) AS yuzde_orani
FROM olist_order_reviews_dataset
GROUP BY review_score
ORDER BY puan DESC;


SELECT 
    CASE 
        WHEN o.order_delivered_customer_date IS NULL THEN 'Teslim Edilmedi / Eksik Tarih'
        WHEN CAST(o.order_delivered_customer_date AS DATE) > CAST(o.order_estimated_delivery_date AS DATE) THEN 'Gecikmeli Teslimat'
        ELSE 'Zamaninda veya Erken Teslimat'
    END AS teslimat_durumu,
    COUNT(DISTINCT o.order_id) AS siparis_sayisi,
    CAST(AVG(CAST(r.review_score AS FLOAT)) AS DECIMAL(4,2)) AS ortalama_puan,
    CAST(
        SUM(CASE WHEN r.review_score IN (1, 2) THEN 1 ELSE 0 END) * 100.0 
        / NULLIF(COUNT(r.review_score), 0) 
        AS DECIMAL(5,2)
    ) AS dusuk_puan_1_2_yuzde
FROM olist_orders_dataset o
LEFT JOIN olist_order_reviews_dataset r ON o.order_id = r.order_id
GROUP BY 
    CASE 
        WHEN o.order_delivered_customer_date IS NULL THEN 'Teslim Edilmedi / Eksik Tarih'
        WHEN CAST(o.order_delivered_customer_date AS DATE) > CAST(o.order_estimated_delivery_date AS DATE) THEN 'Gecikmeli Teslimat'
        ELSE 'Zamaninda veya Erken Teslimat'
    END
ORDER BY siparis_sayisi DESC;


-- SORGU 6: Gecikme gün sayısına göre ortalama puan ve 1-2 yıldız oranı
SELECT 
    CASE 
        WHEN o.order_delivered_customer_date IS NULL THEN '0 - Teslim Edilmedi'
        WHEN DATEDIFF(DAY, CAST(o.order_estimated_delivery_date AS DATE), CAST(o.order_delivered_customer_date AS DATE)) <= 0 THEN '1 - Zamaninda / Erken'
        WHEN DATEDIFF(DAY, CAST(o.order_estimated_delivery_date AS DATE), CAST(o.order_delivered_customer_date AS DATE)) BETWEEN 1 AND 3 THEN '2 - 1-3 Gun Gecikme'
        WHEN DATEDIFF(DAY, CAST(o.order_estimated_delivery_date AS DATE), CAST(o.order_delivered_customer_date AS DATE)) BETWEEN 4 AND 7 THEN '3 - 4-7 Gun Gecikme'
        ELSE '4 - 8+ Gun Gecikme'
    END AS gecikme_segmenti,
    COUNT(DISTINCT o.order_id) AS siparis_sayisi,
    CAST(AVG(CAST(r.review_score AS FLOAT)) AS DECIMAL(4,2)) AS ortalama_puan,
    CAST(
        SUM(CASE WHEN r.review_score IN (1, 2) THEN 1 ELSE 0 END) * 100.0 
        / NULLIF(COUNT(r.review_score), 0) 
        AS DECIMAL(5,2)
    ) AS dusuk_puan_1_2_yuzde
FROM olist_orders_dataset o
LEFT JOIN olist_order_reviews_dataset r ON o.order_id = r.order_id
GROUP BY 
    CASE 
        WHEN o.order_delivered_customer_date IS NULL THEN '0 - Teslim Edilmedi'
        WHEN DATEDIFF(DAY, CAST(o.order_estimated_delivery_date AS DATE), CAST(o.order_delivered_customer_date AS DATE)) <= 0 THEN '1 - Zamaninda / Erken'
        WHEN DATEDIFF(DAY, CAST(o.order_estimated_delivery_date AS DATE), CAST(o.order_delivered_customer_date AS DATE)) BETWEEN 1 AND 3 THEN '2 - 1-3 Gun Gecikme'
        WHEN DATEDIFF(DAY, CAST(o.order_estimated_delivery_date AS DATE), CAST(o.order_delivered_customer_date AS DATE)) BETWEEN 4 AND 7 THEN '3 - 4-7 Gun Gecikme'
        ELSE '4 - 8+ Gun Gecikme'
    END
ORDER BY gecikme_segmenti;


-- SORGU 7: Kategorilere göre gecikmeli teslimat oranı, ortalama puan ve 1-2 yıldız yüzdesi
SELECT 
    COALESCE(t.column2, p.product_category_name, 'unknown') AS kategori,
    COUNT(DISTINCT o.order_id) AS degerlendirilen_siparis_sayisi,
    CAST(
        SUM(
            CASE 
                WHEN o.order_delivered_customer_date IS NOT NULL
                     AND CAST(o.order_delivered_customer_date AS DATE) > CAST(o.order_estimated_delivery_date AS DATE)
                THEN 1 ELSE 0 
            END
        ) * 100.0
        / NULLIF(COUNT(DISTINCT o.order_id), 0)
        AS DECIMAL(5,2)
    ) AS gecikme_orani_yuzde,
    CAST(AVG(CAST(r.review_score AS FLOAT)) AS DECIMAL(4,2)) AS ortalama_puan,
    CAST(
        SUM(CASE WHEN r.review_score IN (1, 2) THEN 1 ELSE 0 END) * 100.0
        / NULLIF(COUNT(r.review_score), 0)
        AS DECIMAL(5,2)
    ) AS dusuk_puan_1_2_yuzde
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi ON o.order_id = oi.order_id
JOIN olist_products_dataset p ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation t ON p.product_category_name = t.column1
JOIN olist_order_reviews_dataset r ON o.order_id = r.order_id
GROUP BY COALESCE(t.column2, p.product_category_name, 'unknown')
HAVING COUNT(DISTINCT o.order_id) >= 200
ORDER BY gecikme_orani_yuzde DESC, dusuk_puan_1_2_yuzde DESC;


-- SORGU 8: En çok ciro (ürün + kargo) getiren ilk 10 kategori ve ortalama sipariş tutarı
-- Neden yapıyoruz? Sadece sipariş adedine değil, şirkete en çok para kazandıran kategorilere odaklanmak için.
SELECT TOP 10
    COALESCE(t.column2, p.product_category_name, 'unknown') AS kategori,
    COUNT(DISTINCT o.order_id) AS siparis_sayisi,
    CAST(SUM(oi.price) AS DECIMAL(12,2)) AS toplam_urun_cirosu,
    CAST(SUM(oi.freight_value) AS DECIMAL(12,2)) AS toplam_kargo_geliri,
    CAST(SUM(oi.price + oi.freight_value) / NULLIF(COUNT(DISTINCT o.order_id), 0) AS DECIMAL(10,2)) AS siparis_basi_ortalama_tutar
FROM olist_orders_dataset o
JOIN olist_order_items_dataset oi ON o.order_id = oi.order_id
JOIN olist_products_dataset p ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation t ON p.product_category_name = t.column1
WHERE o.order_status = 'delivered'
GROUP BY COALESCE(t.column2, p.product_category_name, 'unknown')
ORDER BY toplam_urun_cirosu DESC;


-- SORGU 9: Eyalet (Bölge) bazında sipariş hacmi, gecikme oranı ve ortalama teslim süresi (gün)
-- Neden yapıyoruz? Kargo gecikmelerinin ülkenin hangi bölgelerinde yoğunlaştığını lojistik ekibine göstermek için.
SELECT 
    c.customer_state AS eyalet,
    COUNT(DISTINCT o.order_id) AS teslim_edilen_siparis,
    CAST(AVG(CAST(DATEDIFF(DAY, o.order_purchase_timestamp, o.order_delivered_customer_date) AS FLOAT)) AS DECIMAL(5,1)) AS ortalama_teslim_suresi_gun,
    CAST(
        SUM(CASE WHEN CAST(o.order_delivered_customer_date AS DATE) > CAST(o.order_estimated_delivery_date AS DATE) THEN 1 ELSE 0 END) * 100.0
        / NULLIF(COUNT(DISTINCT o.order_id), 0)
        AS DECIMAL(5,2)
    ) AS gecikme_orani_yuzde
FROM olist_orders_dataset o
JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
HAVING COUNT(DISTINCT o.order_id) >= 500
ORDER BY gecikme_orani_yuzde DESC;