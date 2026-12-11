#!/bin/sh
adduser --disabled-password --no-create-home --uid $idscan scan
adduser --disabled-password --no-create-home --uid $idmedia media
apk add --no-cache samba
