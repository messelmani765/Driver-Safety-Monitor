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

## Démarrage Rapide (depuis ce dossier)

```powershell
# Installer les dépendances Python
pip install -r requirements.txt

# Lancer avec webcam PC
.\start_all.ps1 -Webcam

# Lancer avec ESP32-CAM (détection automatique <reseau>.200 ou IP explicite)
.\start_all.ps1 -Esp32 auto

# Lancer en mode simulation (3 véhicules)
.\start_all.ps1
```

Pour la documentation complète et la structure globale du dépôt, consultez le [README principal](../README.md).
