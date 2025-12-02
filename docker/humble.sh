#!/usr/bin/env bash
set -euo pipefail

IMAGE="go2-humble:latest"
NAME="go2-humble"
WS_HOST="${WS_HOST:-$PWD}"   # 通常は humble_ws で実行する想定
TZ_VAL="${TZ:-Asia/Tokyo}"

# イメージ存在チェック
if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
  echo "[ERR] Docker image '$IMAGE' が見つかりません。先にビルドしてください:"
  echo "      cd ../docker && docker build -t $IMAGE ."
  exit 1
fi

# GUI 判定（DISPLAY が無ければ GUI をスキップ）
NO_GUI=0
if [[ -z "${DISPLAY:-}" ]] || [[ ! -S /tmp/.X11-unix/X0 ]]; then
  NO_GUI=1
fi

# 共通オプション（GPUは使わないので --runtime は指定しない）
RUN_OPTS=(
  --rm -it
  --privileged
  --net=host
  --name "$NAME"
  -e TZ="$TZ_VAL"
  -e RMW_IMPLEMENTATION=rmw_cyclonedds_cpp
  -v "$WS_HOST:/ws:rw"
)

# GUI ありの場合のみ X 関連をマウント
if [[ "$NO_GUI" -eq 0 ]]; then
  echo "[INFO] DISPLAY 検出: $DISPLAY → GUI 有りで起動します"
  # xhost は失敗しても継続
  xhost +local:docker >/dev/null 2>&1 || true

  XAUTH=/tmp/.docker.xauth
  if [[ ! -f "$XAUTH" ]]; then
    touch "$XAUTH"
    xauth nlist "$DISPLAY" 2>/dev/null | sed -e 's/^..../ffff/' | xauth -f "$XAUTH" nmerge - 2>/dev/null || true
    chmod a+r "$XAUTH" || true
  fi

  RUN_OPTS+=(
    -e DISPLAY="$DISPLAY"
    -e QT_X11_NO_MITSHM=1
    -e XAUTHORITY="$XAUTH"
    -v /tmp/.X11-unix:/tmp/.X11-unix:rw
    -v "$XAUTH:$XAUTH"
  )
else
  echo "[INFO] DISPLAY 未設定 or X ソケット無し → GUI なしで起動します"
fi

# コンテナ起動（最初に環境だけ整えてシェルに入る）
exec docker run "${RUN_OPTS[@]}" "$IMAGE" bash -lc '
  set -e
  if [ -f /opt/ros/humble/setup.bash ]; then source /opt/ros/humble/setup.bash; fi
  if [ -f /ws/install/setup.bash ]; then source /ws/install/setup.bash; fi
  echo
  echo "[コンテナ起動OK] /ws にホストの humble_ws がマウントされています。"
  echo "ビルド例（対象パッケージのみ）:"
  echo "  cd /ws && colcon build --symlink-install --event-handlers console_cohesion+ \
        --packages-select lidar_localization_ros2 ndt_omp_ros2"
  echo
  exec bash
'
