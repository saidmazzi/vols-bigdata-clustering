# Segmentation des aéroports américains par clustering

Analyse de **7 millions de vols** intérieurs américains (2025) pour regrouper
les aéroports selon leur trafic, leurs retards et leur position dans le réseau.
Trois méthodes de clustering sont comparées : K-means, DBSCAN et Louvain.

[![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](LIEN_COLAB)

## Objectif

Identifier des groupes d'aéroports aux comportements similaires (grands hubs,
aéroports régionaux, aéroports à retards) et des communautés d'aéroports
fortement reliés entre eux.

## Données

| Source | Contenu | Volume |
|---|---|---|
| [BTS On-Time Performance](https://www.transtats.bts.gov/) | Vols, retards, annulations | 7001619 vols, 12 mois |
| [OpenFlights](https://openflights.org/data.html) | Aéroports (nom, ville, coordonnées) | 350 aéroports |

Les données brutes ne sont pas stockées dans ce dépôt : le notebook les
télécharge directement depuis les sources.

## Architecture

| Outil | Rôle |
|---|---|
| Google Colab | Extraction, nettoyage, agrégation, clustering |
| Google Drive | Stockage des fichiers Parquet intermédiaires |
| Neo4j Aura Free | Base de données graphe, requêtes Cypher |
| Neo4j Bloom / Query | Visualisation du réseau |

Chaîne de traitement : API BTS → Colab (pandas) → Parquet sur Drive →
agrégation → Neo4j Aura → clustering → résultats réécrits dans Neo4j.

## Modèle de graphe

- `(:Airport {iata, name, city, lat, lon, kmeans, dbscan, louvain})`
- `(:Airline {code})`, `(:Month {num})`
- `(:Airport)-[:ROUTE {nbVols, retardMoyen, distance}]->(:Airport)`
- `(:Airline)-[:STAT {nbVols, retardMoyen}]->(:Month)`

Graphe final : 350 aéroports, 6927 routes.

## Exploration

![Retard par compagnie](images/02_retard_compagnies.png)
[Une phrase d'interprétation : quelle compagnie est la plus ponctuelle ?]

![Heatmap compagnie x mois](images/03_heatmap_compagnie_mois.png)
[Une phrase : quels mois sont les plus critiques ?]

![Carte des routes](images/06_carte_routes.png)
[Une phrase : structure en hubs autour de ATL, ORD, DFW...]

## Clustering

### K-means
Variables : nombre de destinations, trafic, distance moyenne, retard moyen
(transformation log et standardisation). k = 4, retenu par la méthode du coude
et le score de silhouette (0,374).

![Coude et silhouette](images/09_coude_silhouette.png)
![Profils des clusters](images/11_profils_clusters.png)

| Cluster | Nom donné | Caractéristiques |
|---|---|---|
| 0 | [Grands hubs] | [Trafic et degré très élevés] |
| 1 | [...] | [...] |

### DBSCAN
350 aéroports atypiques détectés (étiquette -1), par exemple [...].

### Louvain
4 communautés, modularité de 0.258, calculées avec networkx sur le graphe
pondéré par le nombre de vols.

![Communautés Louvain](images/12_carte_louvain.png)
![Graphe Neo4j coloré par communauté](images/15_bloom_louvain.png)

## Résultats et conclusions

- [Résultat 1 : par exemple, les grands hubs concentrent X % du trafic]
- [Résultat 2 : les retards augmentent au fil de la journée]
- [Résultat 3 : les communautés Louvain correspondent aux zones des hubs]

## Limites et pistes

- Aura Free limite la taille du graphe : les vols sont agrégés en routes.
- Graph Data Science n'est pas disponible sur Aura Free : Louvain est calculé
  avec networkx.
- Pistes : ajouter la météo, étudier plusieurs années, prédiction de liens.

## Reproduire le projet

1. Créer une instance gratuite Neo4j Aura.
2. Dans Colab, ajouter les secrets `NEO4J_AURA_URI` et `NEO4J_AURA_PWD`.
3. Ouvrir `notebooks/projet_vols.ipynb` et exécuter toutes les cellules.

## Structure du dépôt

- `notebooks/` : notebook Colab complet
- `neo4j/` : requêtes Cypher
- `images/` : graphiques et captures

## Auteur
Said Mazzi – Data Analyst (AJC Formation)
[Email](mailto:saidmazzi@yahoo.fr)
Said Mazzi – Data Analyst en formation (AJC Formation)
[LinkedIn](VOTRE_LIEN) · [Email](mailto:VOTRE_EMAIL)
