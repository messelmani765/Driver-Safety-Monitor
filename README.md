# Driver Safety Monitor — Détection de Somnolence & Supervision de Flotte en Temps Réel

[![Python](https://img.shields.io/badge/Python-3.9%2B-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-Temps%20R%C3%A9el-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com/)
[![Flutter](https://img.shields.io/badge/Flutter-App%20Conducteur-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![OpenCV](https://img.shields.io/badge/OpenCV-Vision-5C3EE8?style=for-the-badge&logo=opencv&logoColor=white)](https://opencv.org/)
[![MediaPipe](https://img.shields.io/badge/MediaPipe-FaceMesh%20EAR-008080?style=for-the-badge&logo=google&logoColor=white)](https://developers.google.com/mediapipe)
[![YOLOv8](https://img.shields.io/badge/YOLOv8-Ultralytics-111F68?style=for-the-badge)](https://docs.ultralytics.com/)
[![MQTT](https://img.shields.io/badge/MQTT-Mosquitto-660066?style=for-the-badge&logo=eclipse-mosquitto&logoColor=white)](https://mosquitto.org/)
[![ESP32-CAM](https://img.shields.io/badge/Hardware-ESP32--CAM-E7352C?style=for-the-badge&logo=espressif&logoColor=white)](https://www.espressif.com/)

**Driver Safety Monitor** est un système IoT, Vision par Ordinateur et Télématique complet dédié à la **prévention de la somnolence au volant** pour les poids lourds et flottes de véhicules.

> **L'enjeu :** À 90 km/h, un véhicule de 40 tonnes parcourt **125 mètres en 5 secondes**. Détecter un micro-sommeil dès les premières secondes et déclencher une alarme immédiate sauve des vies.

---

## Points Forts du Projet

- **Capture embarquée ESP32-CAM** : streaming vidéo MJPEG continu (`640×480`), torche LED nocturne automatique (GPIO 4) pilotable à distance, IP fixe configurable sur le sous-réseau local et reconnexion Wi-Fi automatique.
- **Détection IA temps réel (règle des 5 secondes)** :
  - **MediaPipe Face Mesh (EAR)** prêt à l'emploi sans entraînement préalable (`Eye Aspect Ratio`), ou **YOLOv8** personnalisé (`models/eyes_best.pt`).
  - Chronomètre temps réel anti-clignement : tolère les clignements normaux (`< 0,3 s`), déclenche un avertissement à `2 s` et passe en état **`Asleep`** à **`5 s`** avec capture photo annotée.
- **Communication hybride IoT (MQTT + HTTP + WebSocket)** : télémétrie publiée via **Eclipse Mosquitto** (`:1883`) avec bascule transparente vers **HTTP REST** (`/api/state`), et diffusion instantanée par **WebSockets** (`:8000`).
- **Tableau de bord de supervision Web (FastAPI + Leaflet + Chart.js)** : carte interactive temps réel, galerie des captures d'incidents, gestion multi-véhicules/conducteurs, éditeur de trajets OSRM et export **Excel (`.xlsx`)**.
- **Application mobile Conducteur (Flutter)** : alarme sonore haute intensité, compte à rebours interactif de **10 s** (*« Je suis réveillé »*) et escalade simulée vers les secours sans réponse.

---

## Architecture du Système

```mermaid
flowchart TD
    subgraph CABIN["Cabine Véhicule"]
        ESP["ESP32-CAM (Flux MJPEG :81/stream)"]
        APP["Application Mobile Flutter"]
    end

    subgraph EDGE_AI["Détection IA (Python)"]
        DETECTOR["detector_eyes.py (MediaPipe EAR / YOLOv8)"]
        TIMER["Chronomètre temps réel 5 s (EyeTimer)"]
    end

    subgraph COMM["Couche Temps Réel"]
        MQTT["Broker MQTT Mosquitto (:1883)"]
        API["Serveur FastAPI + WebSockets (:8000)"]
    end

    subgraph CLOUD["Supervision & Persistance"]
        WEB["Dashboard Web (Leaflet + Chart.js)"]
        DB[("SQLite + Captures JPEG + Logs CSV")]
    end

    ESP -->|"Vidéo MJPEG"| DETECTOR
    DETECTOR --> TIMER
    TIMER -->|"États 2 Hz (MQTT / HTTP)"| MQTT
    TIMER -->|"Capture JPEG à 5 s (POST /api/detections)"| API
    MQTT --> API
    API <--> DB
    API <-->|"WebSockets"| WEB
    API <-->|"WebSockets + Alarmes"| APP
```

---

## Structure du Dépôt

```text
Driver-Safety-Monitor/
├── demarrer_tout.bat                   # Lancement complet sous Windows (Serveur + Mosquitto + ESP32-CAM)
├── demarrer_esp32.bat                  # Alias vers le lancement ESP32-CAM + Web
├── demarrer_web.bat                    # Lancement du serveur Web seul
├── README.md
└── drowsiness-system-v3/
    ├── config.py                       # Point d'entrée de configuration
    ├── requirements.txt                # Dépendances Python
    ├── docker-compose.yml              # Broker Mosquitto via Docker (optionnel)
    ├── start_all.ps1                   # Orchestrateur PowerShell (Mosquitto + FastAPI + Détecteur)
    ├── detector/
    │   ├── detector_eyes.py            # Détecteur principal (MediaPipe EAR / YOLOv8)
    │   ├── detector.py                 # Détecteur multi-classes alternatif
    │   ├── utils.py                    # Chronomètre EyeTimer & simulateur de route GPS
    │   ├── fake_driver.py              # Simulateur multi-véhicules sans caméra
    │   └── build_route.py              # Générateur d'itinéraires réels via OSRM
    ├── esp32_cam/
    │   ├── esp32_cam_driver_safety/
    │   │   └── esp32_cam_driver_safety.ino  # Firmware Arduino ESP32-CAM
    │   ├── upload_esp32.ps1            # Compilation & téléversement via arduino-cli
    │   └── README.md                   # Guide de flashage ESP32-CAM
    ├── flutter_app/
    │   ├── lib/                        # Code source Dart / Flutter
    │   ├── assets/                     # Sons d'alarme (siren.wav, beep.wav) et logos
    │   ├── pubspec.yaml
    │   └── README_FLUTTER.md
    ├── mosquitto/
    │   └── mosquitto.conf              # Configuration du broker MQTT local
    ├── server/
    │   ├── server.py                   # Backend FastAPI (REST + WebSockets + MQTT)
    │   ├── alerts.py                   # Moteur d'alertes à 4 niveaux & escalade
    │   ├── db.py                       # Gestion SQLite (créée automatiquement au démarrage)
    │   ├── config.py                   # Paramètres (seuils 5 s, cooldown, timeouts)
    │   ├── fleet_sim.py                # Simulation de flotte pour les véhicules sans caméra
    │   └── static/                     # Interface Web (HTML, CSS, JS, Leaflet, Chart.js)
    └── training/
        ├── prepare_dataset.py          # Préparation du dataset yeux ouverts/fermés
        ├── train_eyes.py               # Entraînement YOLOv8 personnalisé
        ├── evaluate_eyes.py            # Évaluation du modèle
        └── README_TRAINING.md
```

---

## Installation & Démarrage Rapide

### 1. Prérequis
- **Python 3.9+**
- **Eclipse Mosquitto** (optionnel — le système bascule automatiquement en HTTP si absent, ou via `docker compose up -d` dans `drowsiness-system-v3/`)
- **ESP32-CAM (AI-Thinker)** ou **Webcam PC** (ou mode simulation sans caméra)
- **Flutter SDK 3.x** (optionnel, pour compiler l'application mobile)

### 2. Installation des dépendances Python
```bash
pip install -r drowsiness-system-v3/requirements.txt
```

### 3. Configuration de l'ESP32-CAM (optionnel)
Ouvrez `drowsiness-system-v3/esp32_cam/esp32_cam_driver_safety/esp32_cam_driver_safety.ino` et renseignez vos identifiants Wi-Fi locaux :
```cpp
const char* ssid     = "VOTRE_NOM_WIFI";
const char* password = "VOTRE_MOT_DE_PASSE";
```
Puis téléversez via Arduino IDE ou `drowsiness-system-v3/esp32_cam/upload_esp32.ps1` (voir [esp32_cam/README.md](drowsiness-system-v3/esp32_cam/README.md)).

### 4. Lancement
- **Sous Windows (1 clic avec ESP32-CAM)** : double-cliquez sur `demarrer_tout.bat`.
- **Avec la webcam du PC** :
  ```powershell
  cd drowsiness-system-v3
  .\start_all.ps1 -Webcam
  ```
- **En mode simulation sans caméra (3 véhicules)** :
  ```powershell
  cd drowsiness-system-v3
  .\start_all.ps1
  ```

Ouvrez ensuite **`http://localhost:8000`** sur votre navigateur (ou `http://<IP_DU_PC>:8000` depuis un téléphone sur le même Wi-Fi).

---

## Comptes de Démonstration (Auto-générés au Premier Lancement)

La base SQLite (`server/data/app.db`) et le dossier des captures sont créés automatiquement au démarrage avec des données de démonstration fictives :

| Rôle | Identifiant | Mot de passe | Accès |
| :--- | :--- | :--- | :--- |
| **Superviseur / Flotte** | `police` | `police123` | Interface Web complète (`http://localhost:8000`) |
| **Conducteur (Client)** | `client1` | `client123` | Application mobile Flutter & vue client |

---

## Application Mobile Flutter

```bash
cd drowsiness-system-v3/flutter_app
flutter pub get
flutter run
```
Dans l'écran de connexion de l'application :
- **Adresse serveur** : `<IP_LOCALE_DU_PC>:8000` (affichée au lancement de `start_all.ps1`)
- **Identifiant / Mot de passe** : `client1` / `client123`

---

## Confidentialité & Bonnes Pratiques

- **Aucune donnée sensible incluse** : aucune base de données personnelle, aucune photo réelle, aucun mot de passe Wi-Fi ni jeton d'API n'est stocké dans ce dépôt.
- **Traitement en local (Edge)** : le flux vidéo est analysé en mémoire vive et seules les captures liées à un épisode avéré d'endormissement ($\ge 5\text{ s}$) sont archivées localement.
- **Variables d'environnement** : les notifications Telegram optionnelles utilisent `TELEGRAM_TOKEN` et `TELEGRAM_CHAT_ID` via variables d'environnement.

---

## Auteur

Projet développé par **[@messelmani765](https://github.com/messelmani765)** — Dépôt : [Driver-Safety-Monitor](https://github.com/messelmani765/Driver-Safety-Monitor).
