# BARA IA Studio — Open-Source Image & Video Studio (Google Colab T4)

[![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/HuSL-arRd/bara-ia-studio/blob/main/BARA_IA_ComfyUI_Studio.ipynb)

Studio open source de génération **d'images haute qualité (Ads, UGC, Branding)** et **de vidéos (T2V)** basé sur **ComfyUI**, optimisé pour tourner gratuitement sur **Google Colab (GPU T4 16 Go VRAM)**.

## Modèles inclus (100 % Open Source / Sans clé API)

| Usage | Modèle | Quantization / Taille | VRAM T4 (16 Go) |
| :--- | :--- | :--- | :--- |
| **Images (Ads & Photoréalisme)** | `FLUX.1-dev` (via `city96/FLUX.1-dev-gguf`) | `Q4_K_S` (~6.8 Go) | Compatible |
| **Vidéos (Text-to-Video)** | `Wan 2.1 T2V 1.3B` (`Comfy-Org`) | `FP16` (~2.8 Go) | Compatible (~8.5 Go) |

## Architecture & Persistance (Règles Colab BARA IA)

Ce projet suit l'architecture de persistance Google Drive + isolation `uv` sur SSD local :

- **Code & Repos** : `/content/workspace/repos/ComfyUI` et `/content/workspace/repos/bara-ia-studio`
- **Modèles / Checkpoints (persistants sur Drive)** : `/content/workspace/checkpoints/bara-ia-studio/models/`
- **Rendus / Exports** : `/content/workspace/outputs/bara-ia-studio/`
- **Logs** : `/content/workspace/logs/`
- **Environnement Python (`uv` sur SSD local)** : `/content/venvs/bara-ia-studio`

## Démarrage rapide

1. Clique sur le badge **Open In Colab** ci-dessus (ou ouvre `BARA_IA_ComfyUI_Studio.ipynb` depuis Google Drive).
2. Dans Colab : **Exécution -> Modifier le type d'exécution -> GPU T4**.
3. Exécute les cellules dans l'ordre :
   - Montage de Google Drive + création de `/content/workspace`
   - Installation de ComfyUI + `ComfyUI-Manager` + `ComfyUI-GGUF` + `ComfyUI-VideoHelperSuite` via `uv`
   - Téléchargement des modèles (`FLUX.1-dev Q4_K_S` et/ou `Wan 2.1 1.3B`)
   - Lancement du tunnel `cloudflared` : clique sur l'URL `https://....trycloudflare.com` pour ouvrir l'interface ComfyUI.
4. Dans ComfyUI, charge les workflows prêts à l'emploi depuis `workflows/` :
   - `flux1_dev_gguf_ads_image.json` (Images Ads / UGC 1024x1024 ou 4:5)
   - `wan21_1.3b_t2v_video.json` (Vidéo MP4 832x480)
