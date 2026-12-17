#!/usr/bin/env bash
set -euo pipefail

PROJECT_NAME="bara-ia-studio"
WORKSPACE_ROOT="/content/workspace"
REPOS_DIR="${WORKSPACE_ROOT}/repos"
CKPT_DIR="${WORKSPACE_ROOT}/checkpoints/${PROJECT_NAME}"
OUTPUT_DIR="${WORKSPACE_ROOT}/outputs/${PROJECT_NAME}"
LOGS_DIR="${WORKSPACE_ROOT}/logs"
VENV_DIR="/content/venvs/${PROJECT_NAME}"

COMFY_DIR="${REPOS_DIR}/ComfyUI"
STUDIO_DIR="${REPOS_DIR}/${PROJECT_NAME}"

echo "=== [1/5] Vérification GPU ==="
nvidia-smi || { echo "ERREUR: Aucun GPU détecté. Activez un GPU T4 dans Colab (Exécution -> Modifier le type d'exécution)."; exit 1; }

echo "=== [2/5] Création de l'arborescence persistante dans ${WORKSPACE_ROOT} ==="
mkdir -p "${REPOS_DIR}" "${CKPT_DIR}/models/unet" "${CKPT_DIR}/models/clip" \
         "${CKPT_DIR}/models/vae" "${CKPT_DIR}/models/diffusion_models" \
         "${CKPT_DIR}/models/loras" "${CKPT_DIR}/models/upscale_models" \
         "${OUTPUT_DIR}" "${LOGS_DIR}" "/content/venvs"

echo "=== [3/5] Clonage / Mise à jour de ComfyUI et des Custom Nodes ==="
if [ ! -d "${COMFY_DIR}/.git" ]; then
  git clone --depth 1 https://github.com/comfyanonymous/ComfyUI.git "${COMFY_DIR}"
else
  echo "ComfyUI déjà présent dans ${COMFY_DIR}"
fi

CUSTOM_NODES_DIR="${COMFY_DIR}/custom_nodes"
mkdir -p "${CUSTOM_NODES_DIR}"

clone_or_keep() {
  local url="$1"
  local dest="$2"
  if [ ! -d "${dest}/.git" ]; then
    git clone --depth 1 "${url}" "${dest}"
  else
    echo "Node déjà présent: ${dest}"
  fi
}

clone_or_keep "https://github.com/ltdrdata/ComfyUI-Manager.git" "${CUSTOM_NODES_DIR}/ComfyUI-Manager"
clone_or_keep "https://github.com/city96/ComfyUI-GGUF.git" "${CUSTOM_NODES_DIR}/ComfyUI-GGUF"
clone_or_keep "https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite.git" "${CUSTOM_NODES_DIR}/ComfyUI-VideoHelperSuite"

echo "=== [4/5] Liaison des modèles vers Google Drive (${CKPT_DIR}/models) ==="
if [ -d "${COMFY_DIR}/models" ] && [ ! -L "${COMFY_DIR}/models" ]; then
  cp -rn "${COMFY_DIR}/models/." "${CKPT_DIR}/models/" || true
  rm -rf "${COMFY_DIR}/models"
fi
ln -sfn "${CKPT_DIR}/models" "${COMFY_DIR}/models"

echo "=== [5/5] Environnement Python uv sur SSD local (${VENV_DIR}) ==="
if ! command -v uv >/dev/null 2>&1; then
  pip install -q uv
fi

if [ ! -x "${VENV_DIR}/bin/python" ]; then
  uv venv --system-site-packages "${VENV_DIR}"
fi

uv pip install --python "${VENV_DIR}/bin/python" -r "${COMFY_DIR}/requirements.txt"
uv pip install --python "${VENV_DIR}/bin/python" -r "${STUDIO_DIR}/requirements.txt"

for req in \
  "${CUSTOM_NODES_DIR}/ComfyUI-Manager/requirements.txt" \
  "${CUSTOM_NODES_DIR}/ComfyUI-GGUF/requirements.txt" \
  "${CUSTOM_NODES_DIR}/ComfyUI-VideoHelperSuite/requirements.txt"; do
  if [ -f "${req}" ]; then
    uv pip install --python "${VENV_DIR}/bin/python" -r "${req}"
  fi
done

mkdir -p "${COMFY_DIR}/user/default/workflows"
cp -f "${STUDIO_DIR}/workflows/"*.json "${COMFY_DIR}/user/default/workflows/" || true

echo "Installation terminée !"
