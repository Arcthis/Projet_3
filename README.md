# Projet 3 - Analyse du marché immobilier français

## Contexte et objectifs

Ce projet s'inscrit dans le cadre d'une mission d'analyse de données immobilières confiée par une agence souhaitant mieux comprendre le marché de l'immobilier résidentiel en France métropolitaine pour l'année 2020.

L'objectif est de construire une base de données relationnelle à partir de données brutes provenant de sources publiques, puis d'en extraire des indicateurs clés à l'aide de requêtes SQL. Ces indicateurs permettent de répondre à des questions concrètes sur le marché : volumes de ventes, prix au mètre carré par zone géographique, évolution trimestrielle de l'activité, ou encore comparaisons entre types de biens.

La démarche suivie s'articule en trois grandes étapes :

1. **Collecte et préparation des données** : les fichiers sources (valeurs foncières, référentiel géographique, données communales, ventes) sont nettoyés et standardisés à l'aide de Python, afin d'être exploitables.
2. **Modélisation et création de la base de données** : un modèle conceptuel de données (MCD) est conçu, puis traduit en un schéma relationnel SQL avec quatre tables (Bien, Vente, Commune, Région) et leurs relations.
3. **Analyse** : des requêtes SQL sont rédigées pour répondre aux besoins métier identifiés.

---

## Technologies utilisées

- **Python** — traitement et nettoyage des données (lecture, filtrage, suppression des doublons, typage, export)
- **pandas** — manipulation des fichiers tabulaires au format CSV et Excel
- **Jupyter Notebook** — environnement d'exécution interactif pour les scripts de préparation des données
- **SQL / PostgreSQL** — création du schéma de base de données, définition des contraintes d'intégrité et écriture des requêtes analytiques
- **PGadmin** — Outil de visualisation de la base de données, utile pour visualiser plus facilement ce qu'elle contient et faire des requêtes
- **PlantUML** — modélisation du schéma conceptuel de données (MCD)
- **Excel** — format intermédiaire pour certains fichiers sources et le dictionnaire de données

---

## Installation et utilisation

### Prérequis

- Python avec les bibliothèques `pandas` et `jupyter` installées
- Un système de gestion de base de données PostgreSQL (ou compatible)
- Un outil de connexion à la base de données (par exemple pgAdmin ou DBeaver)

### Étapes

1. **Cloner le dépôt**

   ```bash
   git clone https://github.com/Arcthis/Projet_3.git
   cd Projet_3
   ```

2. **Préparer les données**

   Placer les fichiers sources dans le dossier `Données Immo Traitées/` si ce n'est pas déjà le cas, puis ouvrir et exécuter le notebook `Untitled.ipynb` dans Jupyter. Chaque cellule correspond à un jeu de données : référentiel géographique, biens, communes et ventes. L'exécution produit des fichiers CSV nettoyés prêts à être importés.

3. **Créer la base de données et importer les données**

   Dans le fichier `script.sql`, la première partie permet de créer les tables et les relations de la base de données. Ensuite, il sera possible d'utiliser les autres requêtes pour accéder aux données souhaitées dans le cadre du POC (Proof Of Concept) de ce projet.

4. **Consulter les résultats**

   Les requêtes analytiques sont directement intégrées dans `script.sql`, chaque bloc étant commenté pour indiquer la question à laquelle il répond. Il suffit de les exécuter dans l'ordre ou de manière sélective selon le besoin.

---

## Résultats obtenus

Les requêtes SQL rédigées permettent de répondre à dix indicateurs métier portant sur le premier semestre 2020 :

- Nombre total d’appartements vendus au 1er semestre 2020
- Le nombre de ventes d’appartement par région pour le 1er semestre 2020
- Proportion des ventes d’appartements par le nombre de pièces
- Liste des 10 départements où le prix du mètre carré est le plus élevé
- Prix moyen du mètre carré d’une maison en Île-de-France
- Liste des 10 appartements les plus chers avec la région et le nombre de mètres carrés
- Taux d’évolution du nombre de ventes entre le premier et le second trimestre de 2020
- Le classement des régions par rapport au prix au mètre carré des appartements de plus de 4 pièces
- Liste des communes ayant eu au moins 50 ventes au 1er trimestre
- Différence en pourcentage du prix au mètre carré entre un appartement de 2 pièces et un appartement de 3 pièces
- Les moyennes de valeurs foncières pour le top 3 des communes des départements 6, 13, 33, 59 et 69
- Les 20 communes avec le plus de transactions pour 1000 habitants pour les communes qui dépassent les 10 000 habitants

Ces résultats sont exploitables directement via un outil de requêtage SQL connecté à la base de données constituée.