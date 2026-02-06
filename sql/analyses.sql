
-- 1️⃣ EXTRACTION & KPIs
-- Q1 — MTBF par machine (fiabilité)
-- business
-- Identifier les machines les moins fiables (industrie 4.0).

WITH pannes AS (
    SELECT
        machine_id,
        COUNT(*) AS nb_pannes
    FROM interventions_maintenance
    WHERE panne = true
    GROUP BY machine_id
),
temps_fonctionnement AS (
    SELECT
        machine_id,
        SUM(temps_planifie_heures - temps_arret_heures) AS heures_fonctionnement
    FROM production_journaliere
    GROUP BY machine_id
)
SELECT
    m.machine_id,
    ROUND(tf.heures_fonctionnement / NULLIF(p.nb_pannes, 0), 2) AS mtbf_heures
FROM machines m
LEFT JOIN pannes p ON m.machine_id = p.machine_id
LEFT JOIN temps_fonctionnement tf ON m.machine_id = tf.machine_id
ORDER BY mtbf_heures ASC;


-- Q2 — MTTR par type de maintenance

SELECT
    type_maintenance,
    ROUND(AVG(duree_intervention_heures), 2) AS mttr_heures
FROM interventions_maintenance
WHERE panne = true
GROUP BY type_maintenance
ORDER BY mttr_heures;

-- Q3 — Disponibilité moyenne par site

SELECT
    s.nom_site,
    ROUND(
        SUM(pj.temps_planifie_heures - pj.temps_arret_heures)
        / SUM(pj.temps_planifie_heures),
    3) AS disponibilite
FROM production_journaliere pj
JOIN machines m ON pj.machine_id = m.machine_id
JOIN sites s ON m.site_id = s.site_id
GROUP BY s.nom_site
ORDER BY disponibilite DESC;


-- Q4 — Coûts de maintenance mensuels

SELECT
    DATE_TRUNC('month', date_debut) AS mois,
    ROUND(SUM(cout_intervention), 2) AS cout_total
FROM interventions_maintenance
GROUP BY mois
ORDER BY mois;


-- Q5 — Taux de panne par type de machine

SELECT
    m.type_machine,
    COUNT(*) FILTER (WHERE i.panne = true) AS nb_pannes
FROM interventions_maintenance i
JOIN machines m ON i.machine_id = m.machine_id
GROUP BY m.type_machine
ORDER BY nb_pannes DESC;


-- Q6 — TRS par machine

WITH base AS (
    SELECT
        machine_id,
        SUM(temps_planifie_heures) AS t_planifie,
        SUM(temps_arret_heures) AS t_arret,
        SUM(pieces_bonnes) AS bonnes,
        SUM(pieces_bonnes + pieces_defectueuses) AS total
    FROM production_journaliere
    GROUP BY machine_id
)
SELECT
    machine_id,
    ROUND(
        ((t_planifie - t_arret) / t_planifie) *
        (bonnes::NUMERIC / total),
    3) AS trs
FROM base
ORDER BY trs ASC;


-- 2️⃣ SEGMENTATION & RANKING
-- Q7 — Top 10 machines les plus coûteuses

SELECT
    machine_id,
    ROUND(SUM(cout_intervention), 2) AS cout_total
FROM interventions_maintenance
GROUP BY machine_id
ORDER BY cout_total DESC
LIMIT 10;


-- Q8 — Bottom 5 machines en disponibilité

SELECT
    machine_id,
    ROUND(
        SUM(temps_planifie_heures - temps_arret_heures)
        / SUM(temps_planifie_heures),
    3) AS disponibilite
FROM production_journaliere
GROUP BY machine_id
ORDER BY disponibilite ASC
LIMIT 5;


-- Q9 — Classement des sites par TRS

WITH trs_machine AS (
    SELECT
        machine_id,
        ((SUM(temps_planifie_heures - temps_arret_heures)
        / SUM(temps_planifie_heures))
        *
        (SUM(pieces_bonnes)::NUMERIC /
        SUM(pieces_bonnes + pieces_defectueuses))) AS trs
    FROM production_journaliere
    GROUP BY machine_id
)
SELECT
    s.nom_site,
    ROUND(AVG(t.trs), 3) AS trs_moyen
FROM trs_machine t
JOIN machines m ON t.machine_id = m.machine_id
JOIN sites s ON m.site_id = s.site_id
GROUP BY s.nom_site
ORDER BY trs_moyen DESC;


-- Q10 — Performance des techniciens

SELECT
    t.niveau,
    ROUND(AVG(i.duree_intervention_heures), 2) AS duree_moyenne
FROM interventions_maintenance i
JOIN techniciens t ON i.technicien_id = t.technicien_id
GROUP BY t.niveau
ORDER BY duree_moyenne;

-- 3️⃣ COHORTES & RÉTENTION
-- Q11 — Cohortes machines (année de mise en service)

SELECT
    EXTRACT(YEAR FROM m.date_mise_en_service) AS annee_cohorte,
    ROUND(AVG(i.duree_intervention_heures),2) AS mttr_moyen
FROM machines m
JOIN interventions_maintenance i ON m.machine_id = i.machine_id
WHERE i.panne = true
GROUP BY annee_cohorte
ORDER BY annee_cohorte;


-- Q12 — Évolution MTTR mensuelle

SELECT
    DATE_TRUNC('month', date_debut) AS mois,
    ROUND(AVG(duree_intervention_heures), 2) AS mttr
FROM interventions_maintenance
WHERE panne = true
GROUP BY mois
ORDER BY mois;


-- Q13 — Rétention machines sans panne

SELECT
    COUNT(DISTINCT machine_id) AS machines_sans_panne
FROM machines
WHERE machine_id NOT IN (
    SELECT DISTINCT machine_id
    FROM interventions_maintenance
    WHERE panne = true
);


-- 4️⃣ INSIGHTS & RECOMMANDATIONS
-- Q14 — Machines candidates au remplacement

SELECT
    m.machine_id,
    COUNT(i.intervention_id) AS nb_pannes,
    ROUND(SUM(i.cout_intervention),2) AS cout_total
FROM machines m
JOIN interventions_maintenance i ON m.machine_id = i.machine_id
WHERE i.panne = true
GROUP BY m.machine_id
HAVING COUNT(i.intervention_id) > 15
   AND SUM(i.cout_intervention) > 20000
ORDER BY cout_total DESC;

-- Q15 — Impact maintenance prédictive

SELECT
    type_maintenance,
    ROUND(AVG(duree_intervention_heures),2) AS mttr,
    COUNT(*) AS nb_interventions
FROM interventions_maintenance
WHERE panne = true
GROUP BY type_maintenance;


