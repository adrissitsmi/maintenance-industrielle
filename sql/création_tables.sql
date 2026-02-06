CREATE TABLE sites (
    site_id SERIAL PRIMARY KEY,
    nom_site TEXT,
    region TEXT,
    date_ouverture DATE
);

CREATE TABLE machines (
    machine_id SERIAL PRIMARY KEY,
    site_id INT REFERENCES sites(site_id),
    type_machine TEXT,
    fabricant TEXT,
    date_mise_en_service DATE,
    criticite INT,
    cout_achat NUMERIC
);

CREATE TABLE techniciens (
    technicien_id SERIAL PRIMARY KEY,
    site_id INT REFERENCES sites(site_id),
    specialite TEXT,
    niveau TEXT,
    date_embauche DATE
);

CREATE TABLE interventions_maintenance (
    intervention_id SERIAL PRIMARY KEY,
    machine_id INT REFERENCES machines(machine_id),
    technicien_id INT REFERENCES techniciens(technicien_id),
    date_debut TIMESTAMP,
    date_fin TIMESTAMP,
    type_maintenance TEXT,
    panne BOOLEAN,
    duree_intervention_heures NUMERIC,
    cout_intervention NUMERIC,
    cause_panne TEXT
);

CREATE TABLE production_journaliere (
    production_id SERIAL PRIMARY KEY,
    machine_id INT REFERENCES machines(machine_id),
    date DATE,
    temps_planifie_heures NUMERIC,
    temps_arret_heures NUMERIC,
    pieces_bonnes INT,
    pieces_defectueuses INT
);