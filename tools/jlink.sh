#!/bin/bash
# (c) 2023, ibeeto, Rudolf J Streif
# Functions for Segger JLink debugger probe 
# This script is meant to be sourced by other scripts

# Variables Section


# Code Section
PIDFILE="/run/user/${UID}/jlink.pid"
LOGFILE="/run/user/${UID}/jlink.log"
INTERFACE="JTAG"

SCRIPT_PATH="$( cd "$(dirname ${0})" >/dev/null 2>&1 ; pwd -P )"
PROJECT_PATH="$(dirname ${SCRIPT_PATH})"
JLNAME="JLinkGDBServer"
JLEXEC="${SCRIPT_PATH}/JLink/${JLNAME}"


# Start or stop a running JLink debug server
# $1: device to debug
start_stop_jlinkserver () {
   if [ -f ${PIDFILE} ]; then
      # PID file exists -> stop debugger
      start-stop-daemon --stop --oknodo --user ${USER} --name ${JLNAME} --pidfile ${PIDFILE} --retry 5
      retval=$?
      rm -f ${PIDFILE}
      return $retval
   else
      # PID file does not exist -> launch debugger
      start-stop-daemon --start --oknodo --background --make-pidfile --user ${USER} --chuid ${UID} --name ${JLNAME} --pidfile ${PIDFILE} --startas /bin/bash -- -c "exec ${JLEXEC} -if ${INTERFACE} -device $1 > ${LOGFILE}"
      retval=$?
      return $retval
   fi
}

# Check if JLink debug server is running
check_jlinkserver_running () {
   [ -f ${PIDFILE} ] || return $?
}