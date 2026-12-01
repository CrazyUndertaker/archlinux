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
id -u mosquitto  >/dev/null 2>&1
if [ $? -ne 0 ]
then
	echo "create user and group mosquitto"
	sudo groupadd -g 1883 mosquitto
	sudo useradd -r -u 1883 -g 1883 -s /sbin/nologin mosquitto
	sudo usermod -a -G mosquitto mosquitto
else
	echo "user and group already exists"
fi

# +-----------------------+
# | check for directories |
# +-----------------------+

echo "------------------------------------------------------------------------"
echo "check directories exists"
if [ ! -d /opt/my-docker-containers/mosquitto ]
then
	echo "create directories"
	export MOSQUITTO_CONFIG_FILE=/opt/my-docker-containers/mosquitto/config/mosquitto.conf

	sudo mkdir -p /opt/my-docker-containers/mosquitto/{config,data,log}
	sudo ls -l ${MOSQUITTO_CONFIG_FILE}
	sudo touch ${MOSQUITTO_CONFIG_FILE}
	sudo ls -l ${MOSQUITTO_CONFIG_FILE}
	sudo cat - <<-EOF > ${MOSQUITTO_CONFIG_FILE}
	persistence true
	persistence_location /mosquitto/data/
	log_dest file /mosquitto/log/mosquitto.log
	EOF
	sudo ls -l ${MOSQUITTO_CONFIG_FILE}
	sudo chown -R mosquitto:mosquitto /opt/my-docker-containers/mosquitto
else
	echo "directories already exists"
fi

# +-------------------------------+
# | check docker container exists |
# +-------------------------------+

echo "------------------------------------------------------------------------"
echo "check container mosquitto exists"
docker container ls -a | grep mosquitto$

if [ $? -eq 0 ]
then
	echo "remove existing container"
	docker container stop $(docker container ls -a | grep mosquitto$ | awk '{print $1}')
	docker container rm   $(docker container ls -a | grep mosquitto$ | awk '{print $1}')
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
        --name mosquitto \
        --net=host \
        -v /opt/my-docker-containers/mosquitto/config/mosquitto.conf:/mosquitto/config/mosquitto.conf \
        -v /opt/my-docker-containers/mosquitto/data:/mosquitto/data \
        -v /opt/my-docker-containers/mosquitto/log:/mosquitto/log \
        -v /run/dbus:/run/dbus:ro \
        -d \
        -e USER_ID=$(id -u mosquitto) \
        -e GROUP_ID=$(id -g mosquitto) \
        -e TZ="Europe/Berlin" \
        --restart=unless-stopped \
	--privileged \
        eclipse-mosquitto:2
else
echo "partly"
fi

echo "docker exec -it $(docker container ls -a | grep mosquitto$ | awk '{print $1}') sh"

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
