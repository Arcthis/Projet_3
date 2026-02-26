--------------- | SCRIPT CREATION DE TABLES | ---------------

-- Création de la table Région
CREATE TABLE Region (
  	id_reg INTEGER PRIMARY KEY,                
	reg_nom VARCHAR(255) NOT NULL            
);

-- Création de la table Commune
CREATE TABLE Commune (
    id_code_dep_commune VARCHAR(255) PRIMARY KEY NOT NULL GENERATED ALWAYS AS (code_departement || code_commune) STORED,
    code_reg VARCHAR(255),     
    code_departement VARCHAR(3) NOT NULL,             
    code_commune INTEGER NOT NULL,                    
    nom_commune VARCHAR(255) NOT NULL,                
    nombre_habitants INTEGER
);

-- Création de la table Bien
CREATE TABLE Bien (
    id_bien SERIAL PRIMARY KEY,                 
    id_code_dep_commune VARCHAR(255) NOT NULL GENERATED ALWAYS AS (code_dep || code_com) STORED,
    code_dep VARCHAR(3) NOT NULL,
    code_com INTEGER NOT NULL,
    no_voie INTEGER,                            
    btq VARCHAR(4),
    type_voie VARCHAR(255),                     
    voie VARCHAR(255),                                              
    surface_carrez DOUBLE PRECISION,            
    type_bien VARCHAR(255),                     
    total_pieces INTEGER,         
    prix_metre_carre DOUBLE PRECISION GENERATED ALWAYS AS 
        (CASE 
            WHEN surface_carrez > 0 THEN valeur_totale / surface_carrez
            ELSE 0
         END) STORED
);

-- Création de la table Vente
CREATE TABLE Vente (
    id_vente SERIAL PRIMARY KEY,                
    date DATE NOT NULL,                         
    valeur_totale INTEGER             
);

--------------- | SCRIPT CREATION DES CLES SECONDAIRES ET CREATION DES RELATIONS | ---------------

-- Ajout de la colonne id_reg dans Commune pour la clé étrangère vers Region
ALTER TABLE Commune
ADD COLUMN id_reg INTEGER;

-- Mise en place de la clé étrangère entre Commune et Region
ALTER TABLE Commune
ADD CONSTRAINT fk_commune_region
FOREIGN KEY (id_reg) REFERENCES Region(id_reg);

-- Mise à jour des données pour id_reg dans Commune (code_reg est supposé existant)
UPDATE Commune
SET id_reg = (SELECT id_reg FROM Region WHERE Region.id_reg = Commune.code_reg);

-- Ajout de la colonne id_bien dans Vente pour la clé étrangère vers Bien
ALTER TABLE Vente
ADD COLUMN id_bien INTEGER;

-- Mise en place de la clé étrangère entre Vente et Bien
ALTER TABLE Vente
ADD CONSTRAINT fk_vente_bien
FOREIGN KEY (id_bien) REFERENCES Bien(id_bien);

-- Mise à jour des données pour aligner id_vente et id_bien
UPDATE Vente
SET id_bien = id_vente;

-- Mise en place de la clé étrangère entre Bien et Commune
ALTER TABLE Bien
ADD CONSTRAINT fk_bien_commune
FOREIGN KEY (id_code_dep_commune) REFERENCES Commune(id_code_dep_commune);

--------------- | SCRIPT REQUETES SQL POUR REPONDRE AU BESOIN CLIENT | --------------------

----- | Nombre total d’appartements vendus au 1er semestre 2020 | -----

SELECT COUNT(v.id_vente) AS nombre_total_ventes
FROM Vente v
JOIN Bien b ON v.id_bien = b.id_bien
WHERE 
    v.date >= '01-01-2020' AND v.date <= '06-30-2020'
    AND b.type_bien = 'Appartement';

----- | Le nombre de ventes d’appartement par région pour le 1er semestre 2020 | -----

SELECT 
    r.reg_nom AS region,
    COUNT(v.id_vente) AS nombre_ventes
FROM 
    Vente v
JOIN 
    Bien b ON v.id_bien = b.id_bien
JOIN 
    Commune c ON b.id_code_dep_commune = c.id_code_dep_commune
JOIN 
    Region r ON c.code_reg = r.id_reg
WHERE 
    v.date >= '01-01-2020' AND v.date <= '06-30-2020'
    AND b.type_bien = 'Appartement'
GROUP BY 
    r.reg_nom
ORDER BY 
    nombre_ventes DESC;

----- | Proportion des ventes d’appartements par le nombre de pièces | -----

WITH TotalAppartements AS (
    SELECT COUNT(v.id_vente) AS total_appartements
    FROM Vente v
    JOIN Bien b ON v.id_bien = b.id_bien
    WHERE b.type_bien = 'Appartement'
),
VentesParPieces AS (
    SELECT b.total_pieces, COUNT(v.id_vente) AS ventes_par_pieces
    FROM Vente v
    JOIN Bien b ON v.id_bien = b.id_bien
    WHERE b.type_bien = 'Appartement'
    GROUP BY b.total_pieces
)
SELECT vp.total_pieces, 
       vp.ventes_par_pieces,
       (vp.ventes_par_pieces::FLOAT / ta.total_appartements) * 100 AS proportion
FROM VentesParPieces vp
CROSS JOIN TotalAppartements ta
ORDER BY vp.total_pieces;

----- | Liste des 10 départements où le prix du mètre carré est le plus élevé | -----

SELECT b.code_dep, 
       AVG(b.prix_metre_carre) AS prix_moyen_m2
FROM Bien b
JOIN Commune c ON b.id_code_dep_commune = c.id_code_dep_commune
JOIN Region r ON c.code_reg = r.id_reg
GROUP BY b.code_dep
ORDER BY prix_moyen_m2 DESC
LIMIT 10;

----- | Prix moyen du mètre carré d’une maison en Île-de-France | -----

SELECT AVG(b.prix_metre_carre) AS prix_moyen_m2_maison
FROM Bien b
JOIN Commune c ON b.id_code_dep_commune = c.id_code_dep_commune
JOIN Region r ON c.code_reg = r.id_reg
WHERE b.type_bien = 'Maison'
AND r.reg_nom = 'Ile-de-France';

----- | Liste des 10 appartements les plus chers avec la région et le nombre de mètres carrés | -----

SELECT 
    b.id_bien,
    b.voie,
    b.prix_metre_carre,
    b.surface_carrez,
    c.nom_commune,
    r.reg_nom AS region
FROM 
    Bien b
JOIN 
    Commune c ON b.id_code_dep_commune = c.id_code_dep_commune
JOIN 
    Region r ON c.code_reg = r.id_reg
WHERE 
    b.type_bien = 'Appartement'
ORDER BY 
    b.prix_metre_carre DESC
LIMIT 10;

----- | Taux d’évolution du nombre de ventes entre le premier et le second trimestre de 2020 | -----

WITH ventes_par_trimestre AS (
    SELECT 
        EXTRACT(MONTH FROM v.date) AS mois,
        COUNT(v.id_vente) AS nombre_ventes
    FROM 
        Vente v
    WHERE 
        v.date BETWEEN '2020-01-01' AND '2020-06-30'
    GROUP BY 
        EXTRACT(MONTH FROM v.date)
)

SELECT 
    (SELECT SUM(nombre_ventes) FROM ventes_par_trimestre WHERE mois BETWEEN 1 AND 3) AS ventes_trimestre_1,
    (SELECT SUM(nombre_ventes) FROM ventes_par_trimestre WHERE mois BETWEEN 4 AND 6) AS ventes_trimestre_2,
    ROUND(
        (
            (SELECT COALESCE(SUM(nombre_ventes), 0) FROM ventes_par_trimestre WHERE mois BETWEEN 4 AND 6) -
            (SELECT COALESCE(SUM(nombre_ventes), 0) FROM ventes_par_trimestre WHERE mois BETWEEN 1 AND 3)
        )::numeric /
        NULLIF((SELECT SUM(nombre_ventes) FROM ventes_par_trimestre WHERE mois BETWEEN 1 AND 3), 0) * 100, 
        2
    ) AS taux_evolution
;

----- | Le classement des régions par rapport au prix au mètre carré des appartements de plus de 4 pièces | -----

SELECT 
    r.reg_nom AS region,
    AVG(b.prix_metre_carre) AS prix_moyen_m2
FROM 
    Bien b
JOIN 
    Commune c ON b.id_code_dep_commune = c.id_code_dep_commune
JOIN 
    Region r ON c.code_reg = r.reg_code
WHERE 
    b.type_bien = 'Appartement'
    AND b.total_pieces > 4
GROUP BY 
    r.reg_nom
ORDER BY 
    prix_moyen_m2 DESC;

----- | Liste des communes ayant eu au moins 50 ventes au 1er trimestre | -----

SELECT 
    c.nom_commune,
    COUNT(v.id_vente) AS nombre_ventes
FROM 
    Vente v
JOIN 
    Bien b ON v.id_bien = b.id_bien
JOIN 
    Commune c ON b.id_code_dep_commune = c.id_code_dep_commune
WHERE 
    v.date >= '01-01-2020' AND v.date <= '03-31-2020'
GROUP BY 
    c.nom_commune
HAVING 
    COUNT(v.id_vente) >= 50
ORDER BY 
    nombre_ventes DESC;

----- | Différence en pourcentage du prix au mètre carré entre un appartement de 2 pièces et un appartement de 3 pièces | -----

SELECT 
    ( 
        ( 
            (SELECT AVG(prix_metre_carre) FROM Bien WHERE type_bien = 'Appartement' AND total_pieces = 3)
            -
            (SELECT AVG(prix_metre_carre) FROM Bien WHERE type_bien = 'Appartement' AND total_pieces = 2)
        ) 
        / 
        (SELECT AVG(prix_metre_carre) FROM Bien WHERE type_bien = 'Appartement' AND total_pieces = 2)
    ) * 100 AS difference_pourcentage;

----- | Les moyennes de valeurs foncières pour le top 3 des communes des départements 6, 13, 33, 59 et 69 | -----

WITH Moyenne_Valeur AS (
    SELECT
        c.code_departement,
        c.nom_commune,
        AVG(v.valeur_totale) AS moyenne_valeur_fonciere
    FROM Vente v
    JOIN Bien b ON v.id_bien = b.id_bien
    JOIN Commune c ON b.id_code_dep_commune = c.id_code_dep_commune
    WHERE c.code_departement IN ('06', '13', '33', '59', '69')
    GROUP BY c.code_departement, c.nom_commune
),
Classement AS (
    SELECT 
        code_departement,
        nom_commune,
        moyenne_valeur_fonciere,
        ROW_NUMBER() OVER (PARTITION BY code_departement ORDER BY moyenne_valeur_fonciere DESC) AS rank
    FROM Moyenne_Valeur
)
SELECT
    code_departement,
    nom_commune,
    moyenne_valeur_fonciere
FROM Classement
WHERE rank <= 3
ORDER BY code_departement, moyenne_valeur_fonciere DESC;

----- | Les 20 communes avec le plus de transactions pour 1000 habitants pour les communes qui dépassent les 10 000 habitants | -----

WITH Nombre_Transactions AS (
    SELECT
        c.nom_commune,
        c.nombre_habitants,
        COUNT(v.id_vente) AS nb_transactions
    FROM Vente v
    JOIN Bien b ON v.id_bien = b.id_bien
    JOIN Commune c ON b.id_code_dep_commune = c.id_code_dep_commune
    GROUP BY c.nom_commune, c.nombre_habitants
    HAVING c.nombre_habitants > 10000
),
Transactions_Par_1000_Habitants AS (
    SELECT
        nom_commune,
        nombre_habitants,
        nb_transactions,
        (nb_transactions * 1000.0) / nombre_habitants AS transactions_par_1000
    FROM Nombre_Transactions
)
SELECT
    nom_commune,
    nombre_habitants,
    nb_transactions,
    transactions_par_1000
FROM Transactions_Par_1000_Habitants
ORDER BY transactions_par_1000 DESC
LIMIT 20;
