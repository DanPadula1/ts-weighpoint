#!/bin/bash
# (c) 2023, ibeeto, Rudolf J Streif
# Connect to Weighpoint system via ssh/sftp

# Code Section

SCRIPT_PATH="$( cd "$(dirname ${0})" >/dev/null 2>&1 ; pwd -P )"
PROJECT_PATH="$(dirname ${SCRIPT_PATH})"
BUILD_PATH="${PROJECT_PATH}/build"
DEPLOY_PATH="${PROJECT_PATH}/build/deploy"
KEY_PATH="${PROJECT_PATH}/build/deploy/keys"
USER=$1
SRC=$2
DST=$3

[ -z "${USER}" ] && echo "User name not specified" && exit 1
[ -z "${SRC}" ] && echo "Source file not specified" && exit 1
[ -z "${DST}" ] && echo "Destination not specified" && exit 1

/usr/bin/scp -o IdentitiesOnly=yes -o StrictHostKeyChecking=no -i ${KEY_PATH}/${USER}-sshkey ${SRC} ${USER}@ts-weighpoint:${DST}

