# Analyse de la maintenance industrielle – SQL & Industrie 4.0

## Contexte
Projet Data Analyst simulant une mission en environnement industriel ENTERPRISE.
L’entreprise exploite plusieurs sites de production en France et engage une transformation
industrie 4.0 orientée maintenance prédictive.

## Objectifs business
- Réduire les arrêts non planifiés
- Améliorer la disponibilité des machines
- Optimiser les coûts de maintenance
- Identifier les équipements critiques

## Stack
- PostgreSQL
- SQL (CTE, window functions, agrégations)
- VS Code

## Données
- Machines (~1000)
- Interventions de maintenance (~8000)
- Production journalière (~27000 lignes)
- Techniciens & sites industriels

## KPIs analysés
- MTBF / MTTR
- Disponibilité
- TRS
- Taux de panne
- Coûts de maintenance
- Maintenabilité

## Analyses réalisées
- Extraction & calcul des KPIs industriels
- Segmentation machines / sites / techniciens
- Classements Top / Bottom
- Analyses de cohortes temporelles
- Évaluation de la maintenance prédictive

## Insights clés
- Une minorité de machines concentre la majorité des coûts
- La maintenance prédictive réduit significativement le MTTR
- Certains sites présentent un TRS inférieur aux standards industriels

## Recommandations
- Prioriser la maintenance prédictive sur les machines critiques
- Planifier le remplacement des équipements à faible MTBF
- Harmoniser les pratiques de maintenance entre sites

## Axes d’amélioration
- Intégration de données IoT temps réel
- Modélisation prédictive des pannes
- Dashboard BI (Power BI / Tableau)
