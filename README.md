
https://techshare.co.jp/faq/?p=345881&preview=true

# Quick Start

## 1. Build Docker Image

```sh
cd docker
docker build -t go2-humble:latest .
```

## 2. Setup Workspace

```sh
cd humble_ws
vcs import src < go2.repos
```

## 3. Start Container

```sh
# First time: start container and connect
./docker/humble.sh

# From another terminal: connect to the same container
./docker/humble.sh

# Stop container
cd docker && docker compose down
```

## 4. Build (inside container)

```sh
cd /ws
colcon build --symlink-install
source install/setup.bash
```

# unitree_ros2

setup.sh
```sh
#!/bin/bash
echo "Setup unitree ros2 environment"
#source /opt/ros/foxy/setup.bash
source $HOME/unitree_ros2/cyclonedds_ws/install/setup.bash
export RMW_IMPLEMENTATION=rmw_cyclonedds_cpp
export CYCLONEDDS_URI='<CycloneDDS><Domain><General><Interfaces>
                            <NetworkInterface name="eth0" priority="1" multicast="default" />
                            <NetworkInterface name="wlan0" priority="2" multicast="default" />
                        </Interfaces></General></Domain></CycloneDDS>'
```

rviz
```sh
$ rviz2 -d direct_lidar_inertial_odometry/launch/dlio.rviz
```
