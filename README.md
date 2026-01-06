# Projet SQL : Analyse des performances e‑commerce d’Olist
## 📌 Présentation du projet
Ce projet a pour objectif d’analyser le dataset public d’Olist, une plateforme e‑commerce brésilienne, à l’aide de requêtes SQL simples, lisibles et efficaces.

- L’objectif principal est de démontrer la capacité à :

- structurer un modèle de données en étoile

- nettoyer et préparer les données

- extraire les KPI essentiels

- interpréter les résultats d’un point de vue business

Le projet met en avant une approche analytique claire, centrée sur la compréhension des données et la maîtrise du SQL.

## 📦 Dataset utilisé
Le dataset Olist est un ensemble de données publiques regroupant plusieurs années d’activité e‑commerce au Brésil.
Il contient notamment :

- commandes

- clients

- vendeurs

- produits

- paiements

- avis

- délais de livraison

Ce dataset est disponible sur Kaggle.

## 🛠️ Environnement de travail
Le projet a été réalisé avec :

PostgreSQL pour le stockage et l’exécution des requêtes SQL

DBeaver comme interface de gestion et d’exploration des données

Ces outils ont permis de nettoyer les données, de construire le modèle en étoile et d’effectuer l’ensemble des analyses.

## 🧹 Méthodologie
## 1. Nettoyage des données
Plusieurs opérations ont été réalisées pour assurer la qualité du dataset :

- suppression des doublons

- gestion des valeurs manquantes

- harmonisation des formats de dates

- vérification des types

- normalisation des colonnes

Exemples de requêtes utilisées :

``` sql
-- Suppression des doublons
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
```

```sql
-- Gestion des valeurs manquantes
UPDATE dim_products
SET product_category_name = 'unknown'
WHERE product_category_name IS NULL;
```

```sql
-- Conversion des dates
UPDATE fact_orders
SET order_purchase_timestamp = TO_TIMESTAMP(order_purchase_timestamp, 'YYYY-MM-DD HH24:MI:SS');
```
## 2. Construction du modèle en étoile
Les données ont été organisées autour d’une table de faits centrale et de plusieurs dimensions :

- Tables de faits : commandes, items, paiements, avis

- Tables de dimensions : clients, vendeurs, produits, catégories

Exemple de création de table :

```sql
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
```
## 3. Vérification des anomalies
Des contrôles ont été effectués pour garantir la cohérence des données :

- commandes sans items

- items sans produit

- paiements sans commande

- dates incohérentes (livraison avant achat)

- catégories manquantes ou non traduites

## 📊 Analyse
L’analyse porte sur plusieurs axes :

- volume de commandes

- chiffre d’affaires

- panier moyen

- performance logistique

- satisfaction client

- analyse produits et catégories

Les résultats détaillés sont disponibles dans le rapport PDF.

## 📁 Contenu du dépôt
- report.pdf → rapport complet du projet

- model.png → schéma du modèle en étoile

- queries.sql → requêtes SQL utilisées (nettoyage, création des tables, KPI)

- README.md → ce fichier

## 🚀 Perspectives
Plusieurs pistes d’amélioration sont possibles :

- analyse textuelle des avis clients

- segmentation des clients

- analyse géographique plus poussée

- création d’un tableau de bord Power BI