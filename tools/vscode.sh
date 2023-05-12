#!/bin/bash
# (c) 2023, ibeeto, Rudolf J Streif
# Script to launch VSCode with environment for debugger


# Variables Section

# Code Section
#
SCRIPT_PATH="$( cd "$(dirname ${0})" >/dev/null 2>&1 ; pwd -P )"
PROJECT_PATH="$(dirname ${SCRIPT_PATH})"
CODE="/usr/bin/code"

export PYTHONPATH=/usr/lib64/python3.8
export PYTHONHOME=/usr/bin/python3.8

${CODE} ${PROJECT_PATH}
