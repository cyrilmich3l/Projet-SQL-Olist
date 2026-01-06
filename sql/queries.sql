/* ============================================================
   PROJECT SQL — ANALYSE DU DATASET OLIST
   Fichier : queries.sql
   Description : Requêtes SQL utilisées pour la création du modèle,
                 le nettoyage des données et l’analyse des KPI.
   ============================================================ */


/* ============================================================
   1) CREATION DES TABLES DE DIMENSIONS
   ============================================================ */

-- Table des clients
CREATE TABLE dim_customers AS
SELECT DISTINCT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
FROM olist_customers_dataset;

-- Table des vendeurs
CREATE TABLE dim_sellers AS
SELECT DISTINCT
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
FROM olist_sellers_dataset;

-- Table des produits
CREATE TABLE dim_products AS
SELECT DISTINCT
    product_id,
    product_category_name,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM olist_products_dataset;

-- Table des catégories produits
CREATE TABLE dim_product_category AS
SELECT DISTINCT
    product_category_name,
    product_category_name_english
FROM olist_product_category_name_translation;


/* ============================================================
   2) CREATION DES TABLES DE FAITS
   ============================================================ */

-- Table des commandes
CREATE TABLE fact_orders AS
SELECT
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM olist_orders_dataset;

-- Table des items
CREATE TABLE fact_order_items AS
SELECT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    price,
    freight_value,
    shipping_limit_date
FROM olist_order_items_dataset;

-- Table des paiements
CREATE TABLE fact_payments AS
SELECT
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
FROM olist_order_payments_dataset;

-- Table des avis
CREATE TABLE fact_reviews AS
SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
FROM olist_order_reviews_dataset;


/* ============================================================
   3) NETTOYAGE DES DONNEES
   ============================================================ */

-- Suppression des doublons dans dim_customers
DELETE FROM dim_customers
WHERE customer_id IN (
    SELECT customer_id
    FROM (
        SELECT customer_id,
               ROW_NUMBER() OVER (PARTITION BY customer_unique_id ORDER BY customer_id) AS rn
        FROM dim_customers
    ) t
    WHERE rn > 1
);

-- Gestion des valeurs manquantes dans les catégories produits
UPDATE dim_products
SET product_category_name = 'unknown'
WHERE product_category_name IS NULL;

-- Conversion des dates dans fact_orders
UPDATE fact_orders
SET order_purchase_timestamp = TO_TIMESTAMP(order_purchase_timestamp, 'YYYY-MM-DD HH24:MI:SS');


/* ============================================================
   4) VERIFICATION DES ANOMALIES
   ============================================================ */

-- Commandes sans items
SELECT o.order_id
FROM fact_orders o
LEFT JOIN fact_order_items i ON o.order_id = i.order_id
WHERE i.order_id IS NULL;

-- Items sans produit associé
SELECT item.order_id, item.product_id
FROM fact_order_items item
LEFT JOIN dim_products p ON item.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Paiements sans commande
SELECT pay.order_id
FROM fact_payments pay
LEFT JOIN fact_orders o ON pay.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Dates incohérentes : livraison avant achat
SELECT order_id, order_purchase_timestamp, order_delivered_customer_date
FROM fact_orders
WHERE order_delivered_customer_date < order_purchase_timestamp;


/* ============================================================
   5) ANALYSE — KPI PRINCIPAUX
   ============================================================ */

-- Nombre total de commandes
SELECT COUNT(*) AS total_orders
FROM fact_orders;

-- Chiffre d'affaires total
SELECT SUM(price) AS revenue
FROM fact_order_items;

-- Panier moyen
SELECT SUM(price) / COUNT(DISTINCT order_id) AS avg_basket
FROM fact_order_items;

-- Top 10 catégories par chiffre d'affaires
SELECT
    p.product_category_name,
    SUM(i.price) AS revenue
FROM fact_order_items i
JOIN dim_products p ON i.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY revenue DESC
LIMIT 10;

-- Délai moyen de livraison
SELECT AVG(order_delivered_customer_date - order_purchase_timestamp) AS avg_delivery_time
FROM fact_orders
WHERE order_delivered_customer_date IS NOT NULL;

-- Répartition des avis clients
SELECT review_score, COUNT(*) AS total
FROM fact_reviews
GROUP BY review_score
ORDER BY review_score;

-- Nombre de vendeurs actifs
SELECT COUNT(DISTINCT seller_id) AS active_sellers
FROM fact_order_items;


/* ============================================================
   FIN DU FICHIER
   ============================================================ */
