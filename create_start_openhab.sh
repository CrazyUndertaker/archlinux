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
id -u openhab >/dev/null 2>&1
if [ $? -ne 0 ]
then
	echo "create user and group openhab"
	sudo useradd -r -s /sbin/nologin openhab
	sudo usermod -a -G openhab openhab
else
	echo "user and group already exists"
fi

# +-----------------------+
# | check for directories |
# +-----------------------+

echo "------------------------------------------------------------------------"
echo "check directories exists"
if [ ! -d /opt/my-docker-containers/openhab ]
then
	echo "create directories"

	sudo mkdir -p /opt/my-docker-containers/openhab/{conf,userdata,addons}
	sudo chown -R openhab:openhab /opt/my-docker-containers/openhab
else
	echo "directories already exists"
fi

# +-------------------------------+
# | check docker container exists |
# +-------------------------------+

echo "------------------------------------------------------------------------"
echo "check container openhab exists"
docker container ls -a | grep openhab$

if [ $? -eq 0 ]
then
	echo "remove existing container"
	docker container stop $(docker container ls -a | grep openhab$ | awk '{print $1}')
	docker container rm $(docker container ls -a | grep openhab$ | awk '{print $1}')
else
	echo "no such container openhab"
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
        --name openhab \
        --net=host \
        -v /etc/localtime:/etc/localtime:ro \
        -v /etc/timezone:/etc/timezone:ro \
        -v /opt/my-docker-containers/openhab/conf:/openhab/conf \
        -v /opt/my-docker-containers/openhab/userdata:/openhab/userdata \
        -v /opt/my-docker-containers/openhab/addons:/openhab/addons \
        -d \
        -e USER_ID=$(id -u openhab) \
        -e GROUP_ID=$(id -g openhab) \
        -e CRYPTO_POLICY=unlimited \
        --restart=always \
        openhab/openhab:latest
elif [ 1 -eq 1 ]
then
docker run \
        --name openhab \
        --net=host \
        -v /etc/localtime:/etc/localtime:ro \
        -v /etc/timezone:/etc/timezone:ro \
        -v /opt/containers/openhab/conf:/openhab/conf \
        -v /opt/containers/openhab/userdata:/openhab/userdata \
        -v /opt/containers/openhab/addons:/openhab/addons \
        -d \
        -e USER_ID=$(id -u openhab) \
        -e GROUP_ID=$(id -g openhab) \
        -e CRYPTO_POLICY=unlimited \
        --restart=always \
        openhab/openhab:latest
else
echo "partly"
docker run \
        --name openhab \
        --net=host \
        -v /opt/containers/openhab/conf:/openhab/conf \
        -v /opt/containers/openhab/userdata:/openhab/userdata \
        -v /opt/containers/openhab/addons:/openhab/addons \
        -d \
        -e USER_ID=$(id -u openhab) \
        -e GROUP_ID=$(id -g openhab) \
        -e CRYPTO_POLICY=unlimited \
        --restart=always \
        openhab/openhab:latest
fi

echo "docker exec -it $(docker container ls -a | grep openhab$ | awk '{print $1}') bash"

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
