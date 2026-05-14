#!/bin/bash
# ============================================================
# Nexus – Setup Script für VPS
# Führe dieses Script auf deinem VPS aus
# ============================================================

set -e

echo "🚀 Nexus Setup wird gestartet..."

# 1. Prüfen ob Docker installiert ist
if ! command -v docker &> /dev/null; then
  echo "📦 Docker wird installiert..."
  curl -fsSL https://get.docker.com | sh
  sudo usermod -aG docker $USER
  echo "✅ Docker installiert"
else
  echo "✅ Docker bereits installiert"
fi

# 2. Prüfen ob Docker Compose installiert ist
if ! command -v docker compose &> /dev/null; then
  echo "📦 Docker Compose Plugin wird installiert..."
  sudo apt-get update
  sudo apt-get install -y docker-compose-plugin
  echo "✅ Docker Compose installiert"
else
  echo "✅ Docker Compose bereits installiert"
fi

# 3. .env Datei anlegen falls nicht vorhanden
if [ ! -f .env ]; then
  echo "⚙️  .env Datei wird angelegt..."
  cp .env.example .env
  echo ""
  echo "⚠️  WICHTIG: Bitte .env Datei mit deinen Passwörtern befüllen!"
  echo "   nano .env"
  echo ""
  exit 1
fi

# 4. Docker Container starten
echo "🐳 Docker Container werden gestartet..."
docker compose up -d

# 5. Warten bis DB bereit ist
echo "⏳ Warte auf Datenbank..."
sleep 15

# 6. Status prüfen
echo ""
echo "✅ Nexus Setup abgeschlossen!"
echo ""
echo "📊 Services:"
docker compose ps
echo ""
echo "🗄️  Datenbank:   localhost:3306"
echo "🖥️  phpMyAdmin:  http://localhost:8080"
echo ""
echo "Nächster Schritt: Power BI mit MariaDB verbinden"
echo "  Host:     deine-vps-ip"
echo "  Port:     3306"
echo "  Database: nexus"
