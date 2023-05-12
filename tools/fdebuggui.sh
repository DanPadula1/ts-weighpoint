#!/bin/bash
# (c) 2023, ibeeto, Rudolf J Streif
# Script to launch GDB GUI web debugger


# Variables Section

# List of target machines
declare -A MACHINES
MACHINES["verdin-imx8mm"]="MIMX8MM6_M4"
MACHINES["verdin-imx8mp"]="MIMX8ML8_M7"

# List of target firmware applications
declare -A IMAGES
IMAGES["weighpoint"]="weighpoint_rtos_imxcm7.elf"


# Code Section
DEVICE=""

SCRIPT_PATH="$( cd "$(dirname ${0})" >/dev/null 2>&1 ; pwd -P )"
PROJECT_PATH="$(dirname ${SCRIPT_PATH})"
FW_PATH="${PROJECT_PATH}/firmware"

DEBUGGER="${FW_PATH}/toolchains/arm-gnu-toolchain-12.2.rel1-x86_64-arm-none-eabi/bin/arm-none-eabi-gdb"
GDBGUI="${SCRIPT_PATH}/gdbgui"

source ${SCRIPT_PATH}/jlink.sh

export ARMGCC_DIR=${FW_PATH}/toolchains/${TOOLCHAIN}

select_machine () {
   PS3="Please choose the machine to debug: "
   select MACHINE in "${!MACHINES[@]}"
   do
      [ $REPLY -ge 1 -a $REPLY -le ${#MACHINES[@]} 2>/dev/null ] && break
      printf "Invalid option.\n"
   done
      DEVICE=${MACHINES[${MACHINE}]}
}

select_image () {
   PS3="Please choose the image to debug: "
   select IMAGE in "${!IMAGES[@]}"
   do
      [ $REPLY -ge 1 -a $REPLY -le ${#IMAGES[@]} 2>/dev/null ] && break
      printf "Invalid option.\n"
   done
   SRC_PATH="${FW_PATH}/src/${IMAGE}"
   IMAGE="${IMAGES[${IMAGE}]}"
}


printf "\n\n"
printf "Launching Command Line Debugger\n"
printf "===============================\n\n"

# Check if debug server is running -> if not ask for target and launch
if ! check_jlinkserver_running; then
   printf "Debug server not running.\n\n"
   select_machine
   printf "Launching debug server... "
   start_stop_jlinkserver ${DEVICE}
   if [ "$?" -eq 0 ]; then
      printf "OK\n\n"
   else
      printf "FAIL\n"
      exit 1
   fi
fi

select_image
printf "\n"

# Launch the debugger
export PYTHONPATH=/usr/lib64/python3.8 
pushd ${SRC_PATH}/armgcc/ddr_debug >/dev/null 2>/dev/null
${GDBGUI} -g "${DEBUGGER} --command=${SCRIPT_PATH}/gdb.cmds ${IMAGE}"
popd >/dev/null 2>/dev/null
start_stop_jlinkserver ${DEVICE}
