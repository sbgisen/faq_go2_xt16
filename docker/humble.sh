#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

CONTAINER_NAME="go2-humble"

# 既に起動済みならexecで入る
if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
  echo "[INFO] コンテナ起動済み → exec で接続します"
  exec docker exec -it "$CONTAINER_NAME" bash
fi

# GUI判定
if [[ -n "${DISPLAY:-}" ]] && [[ -S /tmp/.X11-unix/X0 ]]; then
  echo "[INFO] DISPLAY 検出 → GUI 有りで起動します"
  xhost +local:docker 2>/dev/null || true
  # xauth設定
  XAUTH=/tmp/.docker.xauth
  touch "$XAUTH"
  xauth nlist "$DISPLAY" 2>/dev/null | sed -e 's/^..../ffff/' | xauth -f "$XAUTH" nmerge - 2>/dev/null || true
  chmod a+r "$XAUTH" 2>/dev/null || true

  docker compose --profile gui up -d ros2-gui
else
  echo "[INFO] DISPLAY 未設定 → GUI なしで起動します"
  docker compose up -d ros2
fi

# 起動後にexecで接続
exec docker exec -it "$CONTAINER_NAME" bash
