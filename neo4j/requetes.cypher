// ===== Contraintes =====
CREATE CONSTRAINT IF NOT EXISTS FOR (a:Airport) REQUIRE a.iata IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (c:Airline) REQUIRE c.code IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (m:Month) REQUIRE m.num IS UNIQUE;

// ===== Chargement (exécuté depuis Python avec le paramètre $rows) =====
UNWIND $rows AS r
MATCH (o:Airport {iata:r.Origin}), (d:Airport {iata:r.Dest})
MERGE (o)-[x:ROUTE]->(d)
SET x.nbVols=r.nbVols, x.retardMoyen=r.retardMoyen, x.distance=r.distance;

// ===== Top 20 des aéroports par trafic =====
MATCH (a:Airport)-[r:ROUTE]->()
RETURN a.iata AS aeroport, a.city AS ville, sum(r.nbVols) AS nbVols,
       round(sum(r.nbVols*r.retardMoyen)/sum(r.nbVols), 1) AS retardMoyen
ORDER BY nbVols DESC LIMIT 20;

// ===== Compagnies les plus en retard =====
MATCH (c:Airline)-[s:STAT]->()
RETURN c.code AS compagnie, sum(s.nbVols) AS nbVols,
       round(sum(s.nbVols*s.retardMoyen)/sum(s.nbVols), 1) AS retardMoyen
ORDER BY retardMoyen DESC;

// ===== Routes les plus fréquentées =====
MATCH (a:Airport)-[r:ROUTE]->(b:Airport)
RETURN a.iata + ' -> ' + b.iata AS route, r.nbVols AS nbVols
ORDER BY nbVols DESC LIMIT 10;

// ===== Destinations à 2 escales depuis JFK =====
MATCH (:Airport {iata:'JFK'})-[:ROUTE*1..2]->(d:Airport)
RETURN count(DISTINCT d) AS destinations;

// ===== Visualisation du réseau =====
MATCH (a:Airport)-[r:ROUTE]->(b:Airport) WHERE r.nbVols > 3000
RETURN a, r, b;
