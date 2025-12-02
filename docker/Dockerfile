FROM arm64v8/ubuntu:jammy
SHELL ["/bin/bash", "-c"]
ENV DEBIAN_FRONTEND=noninteractive
ARG ROS_DISTRO=humble
ARG INSTALL_PACKAGE=desktop

# まず repo を有効化
RUN apt-get update -q && apt-get install -y --no-install-recommends software-properties-common && \
    add-apt-repository -y universe && add-apt-repository -y multiverse && add-apt-repository -y restricted && \
    apt-get update -q

# sources.list を arm64ポート用に設定（arch フィルタは付けない）
RUN printf '%s\n' \
  'deb http://ports.ubuntu.com/ubuntu-ports jammy main restricted universe multiverse' \
  'deb http://ports.ubuntu.com/ubuntu-ports jammy-updates main restricted universe multiverse' \
  'deb http://ports.ubuntu.com/ubuntu-ports jammy-backports main restricted universe multiverse' \
  'deb http://ports.ubuntu.com/ubuntu-ports jammy-security main restricted universe multiverse' \
  > /etc/apt/sources.list && \
  apt-get update -q

# その後に必要パッケージを入れる
RUN apt-get install -y --no-install-recommends \
      apt-utils \
      curl gnupg2 lsb-release ca-certificates \
      build-essential cmake pkg-config \
      git wget nano vim tmux \
      iputils-ping net-tools \
      python3-pip python3-argcomplete \
      libpcap-dev && \
    rm -rf /var/lib/apt/lists/*

RUN python3 -m pip install --no-cache-dir -U pip && \
    python3 -m pip install --no-cache-dir \
      rosdep vcstool colcon-common-extensions && \
    rosdep init || true

# ROS 2 リポジトリ追加 & ROS 本体
RUN set -e; \
    apt-get update -q && \
    curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
      -o /usr/share/keyrings/ros-archive-keyring.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(lsb_release -cs) main" \
      > /etc/apt/sources.list.d/ros2.list && \
    apt-get update -q && \
    apt-get install -y --no-install-recommends \
      ros-${ROS_DISTRO}-${INSTALL_PACKAGE} && \
    echo "source /opt/ros/${ROS_DISTRO}/setup.bash" >> /root/.bashrc && \
    rm -rf /var/lib/apt/lists/*

# よく使う ROS パッケージ
RUN apt-get update -q && \
    apt-get install -y --no-install-recommends \
      ros-humble-tf-transformations \
      ros-humble-turtlebot3 \
      ros-humble-turtlebot3-msgs \
      ros-humble-gazebo-msgs \
      ros-humble-laser-proc \
      ros-humble-ros-ign-bridge \
      ros-humble-rqt* \
      ros-humble-topic-tools \
      ros-humble-controller-interface \
      ros-humble-effort-controllers \
      ros-humble-joint-trajectory-controller \
      ros-humble-robot-localization \
      ros-humble-ros2-control \
      ros-humble-ros2-controllers \
      ros-humble-pointcloud-to-laserscan \
      ros-humble-rosidl-generator-dds-idl \
      ros-humble-rmw-cyclonedds-cpp \
      ros-humble-pcl-conversions \
      ros-humble-pcl-ros \
      ros-humble-spatio-temporal-voxel-layer \
      ros-humble-navigation2 \
      ros-humble-nav2-bringup && \
    rm -rf /var/lib/apt/lists/*

# GTSAM
RUN add-apt-repository -y ppa:borglab/gtsam-release-4.1 && \
    apt-get update -q && \
    apt-get install -y --no-install-recommends \
      libgtsam-dev libgtsam-unstable-dev && \
    rm -rf /var/lib/apt/lists/*

# rosdep 初期化（root でOK）+ pip
RUN rosdep init || true && \
    python3 -m pip install --no-cache-dir \
      transforms3d websocket-client catmux distro

# rapidjson 警告の抑制：コンパイルフラグ & 最小パッチの両対応
ENV CXXFLAGS="-Wno-error -Wno-unknown-pragmas -Wno-error=pragmas -Wno-array-bounds"

# Livox-SDK2 のビルド
RUN git clone --depth=1 https://github.com/Livox-SDK/Livox-SDK2.git && \
    # rapidjson の "array - bounds" を "array-bounds" に置換（GCC 警告対策）
    sed -i 's/array - bounds/array-bounds/g' Livox-SDK2/3rdparty/rapidjson/internal/dtoa.h && \
    mkdir -p Livox-SDK2/build && cd Livox-SDK2/build && \
    cmake -DCMAKE_BUILD_TYPE=Release \
          -DCMAKE_CXX_FLAGS="$CXXFLAGS" \
          -DBUILD_EXAMPLES=OFF .. && \
    make -j"$(nproc)" && make install && \
    ldconfig && \
    cd / && rm -rf Livox-SDK2

# 最後に軽くクリーン
RUN apt-get clean && rm -rf /var/lib/apt/lists/*
