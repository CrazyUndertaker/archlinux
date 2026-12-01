#!/usr/bin/bash

# +----------------------------------------------------------------+
# |                             _           _                      |
# |                            | |         | |                     |
# |       ___  _ __   ___ _ __ | |__   __ _| |__                   |
# |      / _ \| '_ \ / _ \ '_ \| '_ \ / _` | '_ \                  |
# |     | (_) | |_) |  __/ | | | | | | (_| | |_) |                 |
# |      \___/| .__/ \___|_| |_|_| |_|\__,_|_.__/                  |
# |           | |                                                  |
# |           |_|          _            _                          |
# |                       | |          | |                         |
# |       __ _ ___      __| | ___   ___| | _____ _ __              |
# |      / _` / __|    / _` |/ _ \ / __| |/ / _ \ '__|             |
# |     | (_| \__ \   | (_| | (_) | (__|   <  __/ |                |
# |      \__,_|___/    \__,_|\___/ \___|_|\_\___|_|                |
# |                                                                |
# |  2024-12-24                                 by CrazyUndertaker |
# +----------------------------------------------------------------+

# +------------------------+
# | check for user & group |
# +------------------------+

echo "------------------------------------------------------------------------"
echo "check user exists"
id -u zigbee2mqtt  >/dev/null 2>&1
if [ $? -ne 0 ]
then
	echo "create user and group zigbee2mqtt"
	sudo useradd -r -s /sbin/nologin zigbee2mqtt
	sudo usermod -a -G zigbee2mqtt zigbee2mqtt
else
	echo "user and group already exists"
fi

# +-----------------------+
# | check for directories |
# +-----------------------+

echo "------------------------------------------------------------------------"
echo "check directories exists"
if [ ! -d /opt/my-docker-containers/zigbee2mqtt ]
then
	echo "create directories"
	sudo mkdir -p /opt/my-docker-containers/zigbee2mqtt/{data}
	sudo chown -R mosquitto:mosquitto /opt/my-docker-containers/zigbee2mqtt
else
	echo "directories already exists"
fi

# +-------------------------------+
# | check docker container exists |
# +-------------------------------+

echo "------------------------------------------------------------------------"
echo "check container zigbee2mqtt exists"
docker container ls -a | grep zigbee2mqtt$

if [ $? -eq 0 ]
then
	echo "remove existing container"
	docker container stop $(docker container ls -a | grep zigbee2mqtt$ | awk '{print $1}')
	docker container rm   $(docker container ls -a | grep zigbee2mqtt$ | awk '{print $1}')
else
	echo "no such container mosquitto"
fi

# +------------------------+
# | start docker container |
# +------------------------+

echo "------------------------------------------------------------------------"
echo "start docker container"
if [ 1 -eq 1 ]
then
echo "ORIGINAL"
docker run \
        --name zigbee2mqtt \
        --net=host \
        -v /opt/my-docker-containers/zigbee2mqtt/data:/app/data \
        -v /run/udev:/run/udev:ro \
        -d \
        -e USER_ID=$(id -u zigbee2mqtt) \
        -e GROUP_ID=$(id -g zigbee2mqtt) \
        -e TZ="Europe/Berlin" \
        --restart=unless-stopped \
	--privileged \
        koenkk/zigbee2mqtt
else
echo "partly"
fi

echo "docker exec -it $(docker container ls -a | grep zigbee2mqtt$ | awk '{print $1}') sh"

echo "takes ~5 min"
date +%F\ %H:%M
docker ps
while :
do
	[ $(date +%S) -le 15 ] && date +%F\ %H:%M
	docker ps | grep -wq starting
	[ $? -ne 0 ] && break
	sleep 15
done
date +%F\ %H:%M
docker ps

# EOF
