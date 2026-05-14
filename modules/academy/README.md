# Nexus – Academy Modul

Erstes Modul der Nexus-Plattform. Basiert auf der DIEBOLD Academy als Use Case.

## Datenmodell

Star Schema nach Kimball-Ansatz:

```
dim_zeit ──┐
dim_kurs ──┤── fakt_kursdurchfuehrung ──── fakt_feedback
dim_ihk  ──┤
dim_bew. ──┘
```

## Datenquellen

| Quelle | Inhalt | Import |
|--------|--------|--------|
| Excel | Buchungen, Teilnehmer, Umsatz | CSV → MariaDB |
| Bewertungsbogen App | Prüfungsergebnisse | Export → MariaDB |
| Google Reviews | Kundenbewertungen (Sterne) | Manuell → MariaDB |
| Kursfeedback intern | Zwischenfeedback Teilnehmer | Fragebogen → MariaDB |

## Power BI Views

| View | Dashboard | BSC-Perspektive |
|------|-----------|-----------------|
| `v_rentabilitaet` | Rentabilität & Break-Even | Finanzen |
| `v_pruefungserfolg` | Prüfungserfolg | Kunden |
| `v_buchungsentwicklung` | Wachstum & Buchungen | Potenzial |
| `v_kundenzufriedenheit` | Kundenzufriedenheit | Kunden |

## Setup

```bash
# Schema laden (wird automatisch beim docker compose up ausgeführt)
docker exec -i nexus-db mysql -u nexus -p nexus < database/schema.sql
```
