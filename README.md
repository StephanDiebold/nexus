# Nexus

> Verbindung. Verknüpfung. Vernetzung.

Nexus ist eine modulare CRM- und Prozessplattform, entwickelt für Dienstleistungs- und Bildungsunternehmen. Das System verbindet Anfragen, Angebote, Buchungen, Kursmanagement, Feedback und Business Intelligence in einer zentralen Plattform.

## Vision

```
Anfrage → Angebot → Buchung → Rechnung
                                   ↓
                           Kursdurchführung
                                   ↓
                   Feedback → Prüfungsergebnis
                                   ↓
                           BI / Auswertung
```

## Module

| Modul | Beschreibung | Status |
|-------|-------------|--------|
| `academy` | Kursmanagement, Teilnehmer, Prüfungen – DIEBOLD Academy als erster Use Case | 🚧 In Entwicklung |
| `crm` | Kontakte, Anfragen, Angebote, Buchungen, Rechnungen | 📋 Geplant |
| `bi` | Dashboards, KPIs, Reporting (Power BI) | 🚧 In Entwicklung |
| `ai` | KI-gestützte Lehre, KI-Dozent | 📋 Geplant |

## Technologie-Stack

- **Datenbank:** MariaDB (Docker)
- **Backend:** (geplant)
- **BI:** Power BI Desktop
- **Infrastruktur:** Docker, VPS

## Quick Start

```bash
# Repository klonen
git clone https://github.com/diebold/nexus.git
cd nexus

# Docker Container starten
docker-compose up -d

# Datenbank initialisieren
docker exec -i nexus-db mysql -u nexus -pnexus nexus < modules/academy/database/schema.sql
```

## Projektstruktur

```
nexus/
├── modules/
│   ├── academy/          # DIEBOLD Academy – erster Use Case
│   │   ├── database/     # Schema, Migrationen, Seed-Daten
│   │   └── bi/           # Power BI Dateien
│   ├── crm/              # CRM-Modul (geplant)
│   └── ai/               # KI-Modul (geplant)
├── infrastructure/
│   ├── docker/           # Docker-Konfigurationen
│   └── nginx/            # Nginx Reverse Proxy
├── docs/                 # Dokumentation
├── scripts/              # Hilfsskripte
└── docker-compose.yml    # Hauptkonfiguration
```

## Entwicklung

Entwickelt von Stephan Diebold | DIEBOLD Consulting GmbH
