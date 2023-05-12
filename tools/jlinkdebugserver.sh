#!/bin/bash
# (c) 2023, ibeeto, Rudolf J Streif
# Script to launch Segger JLink debugger probe


# Variables Section

# List of target machines
declare -A MACHINES
MACHINES["verdin-imx8mm"]="MIMX8MM6_M4"
MACHINES["verdin-imx8mp"]="MIMX8ML8_M7"


# Code Section
DEVICE=""

SCRIPT_PATH="$( cd "$(dirname ${0})" >/dev/null 2>&1 ; pwd -P )"
PROJECT_PATH="$(dirname ${SCRIPT_PATH})"

source ${SCRIPT_PATH}/jlink.sh

select_machine () {
   PS3="Please choose the machine to debug: "
   select MACHINE in "${!MACHINES[@]}"
   do
      [ $REPLY -ge 1 -a $REPLY -le ${#MACHINES[@]} 2>/dev/null ] && break
      printf "Invalid option.\n"
   done
      DEVICE=${MACHINES[${MACHINE}]}
}


printf "\n\n"
printf "Launching JLink Debug Server\n"
printf "============================\n\n"

if ! check_jlinkserver_running; then
   select_machine
   printf "Launching debug server... "
else
   printf "Stopping running debug server... "
fi
start_stop_jlinkserver ${DEVICE}
if [ "$?" -eq 0 ]; then
   printf "OK\n"
else
   printf "FAIL\n"
fi
printf "\n"


