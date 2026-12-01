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
id -u assistant >/dev/null 2>&1
if [ $? -ne 0 ]
then
	echo "create user and group assistant"
	sudo useradd -r -s /sbin/nologin assistant
	sudo usermod -a -G assistant assistant
else
	echo "user and group already exists"
fi

# +-----------------------+
# | check for directories |
# +-----------------------+

echo "------------------------------------------------------------------------"
echo "check directories exists"
if [ ! -d /opt/my-docker-containers/homeassistant ]
then
	echo "create directories"

	sudo mkdir -p /opt/my-docker-containers/homeassistant/{conf,userdata,addons}
	sudo chown -R assistant:assistant /opt/my-docker-containers/homeassistant
else
	echo "directories already exists"
fi

# +-------------------------------+
# | check docker container exists |
# +-------------------------------+

echo "------------------------------------------------------------------------"
echo "check container homeassistant exists"
docker container ls -a | grep homeassistant$

if [ $? -eq 0 ]
then
	echo "remove existing container"
	docker container stop $(docker container ls -a | grep homeassistant$ | awk '{print $1}')
	docker container rm $(docker container ls -a | grep homeassistant$ | awk '{print $1}')
else
	echo "no such container homeassistant"
fi

# +------------------------+
# | start docker container |
# +------------------------+

echo "------------------------------------------------------------------------"
echo "start docker container"
if [ 1 -eq 1 ]
then
echo "ORIGINAL"
set -x
docker run \
        --name homeassistant \
        --net=host \
        -v /opt/my-docker-containers/homeassistant/conf:/config \
        -v /run/dbus:/run/dbus:ro \
        -d \
        -e USER_ID=$(id -u assistant) \
        -e GROUP_ID=$(id -g assistant) \
        -e TZ="Europe/Berlin" \
        --restart=unless-stopped \
	--privileged \
        ghcr.io/home-assistant/home-assistant:stable
set +x
else
echo "partly"
fi

echo "docker exec -it $(docker container ls -a | grep assistant$ | awk '{print $1}') bash"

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
