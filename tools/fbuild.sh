#!/bin/bash
# (c) 2023, ibeeto, Rudolf J Streif
# Build script for FreeRTOS builds for Thayer Scale WeighPoint project 

# Variables Section

declare -A MACHINES
MACHINES["verdin-imx8mm"]="arm-gnu-toolchain-12.2.rel1-x86_64-arm-none-eabi"
MACHINES["verdin-imx8mp"]="arm-gnu-toolchain-12.2.rel1-x86_64-arm-none-eabi"

# List of target firmware applications
declare -A IMAGES
IMAGES["weighpoint"]="weighpoint_rtos_imxcm7"

# List of target image types
declare -A IMAGETYPES
IMAGETYPES["production"]="release"
IMAGETYPES["development"]="debug"


# Code Section
MACHINE=""
IMAGE=""
IMAGETYPE=""


FWNAME="rproc_fw.ddr"


SCRIPT_PATH="$( cd "$(dirname ${0})" >/dev/null 2>&1 ; pwd -P )"
PROJECT_PATH="$(dirname ${SCRIPT_PATH})"
FW_PATH="${PROJECT_PATH}/firmware"

select_machine () {
   PS3="Please choose the machine to build for: "
   select MACHINE in "${!MACHINES[@]}"
   do
      [ $REPLY -ge 1 -a $REPLY -le ${#MACHINES[@]} 2>/dev/null ] && break
      printf "Invalid option.\n"
   done
      YP_DEPLOY_PATH="${PROJECT_PATH}/build/deploy/images/${MACHINE}"
      TOOLCHAIN=${MACHINES[${MACHINE}]}
}

select_image () {
   PS3="Please choose the image to build: "
   select IMAGE in "${!IMAGES[@]}"
   do
      [ $REPLY -ge 1 -a $REPLY -le ${#IMAGES[@]} 2>/dev/null ] && break
      printf "Invalid option.\n"
   done
   SRC_PATH="${FW_PATH}/src/${IMAGE}"
   IMAGE="${IMAGES[${IMAGE}]}"
}

select_image_type () {
   PS3="Please choose the image type to build: "
   select IMAGETYPE in "${!IMAGETYPES[@]}"
   do
      [ $REPLY -ge 1 -a $REPLY -le ${#IMAGETYPES[@]} 2>/dev/null ] && break
      printf "Invalid option.\n"
   done
   IMAGETYPE="${IMAGETYPES[${IMAGETYPE}]}"
}

cleanup () {
   # can only be called from within build directory
   sh ${SRC_PATH}/armgcc/clean.sh
   rm ${SRC_PATH}/armgcc/build_log.txt
   rm ${SRC_PATH}/armgcc/output.map
}

printf "\n\n"
printf "BUILDING FreeRTOS IMAGE\n"
printf "=======================\n\n"

select_machine
printf "\n"
select_image
printf "\n"
select_image_type
printf "\n"

# Setup build environment
export ARMGCC_DIR=${FW_PATH}/toolchains/${TOOLCHAIN}

# build
printf "Building FreeRTOS image from ${SRC_PATH}...\n\n"
pushd ${SRC_PATH}/armgcc >/dev/null 2>/dev/null
sh build_ddr_${IMAGETYPE}.sh
grep -iF 'error' build_log.txt
if [ $? -eq 0 ]; then
   printf "\n"
   printf "FAIL: Building failed.\n"
   printf "\n\n"
   cleanup
   popd >/dev/null 2>/dev/null
   exit 1
fi

mkdir -p ${YP_DEPLOY_PATH}

if [ -d ${YP_DEPLOY_PATH} ]; then
   cp ddr_${IMAGETYPE}/${IMAGE}.bin ${YP_DEPLOY_PATH}
   rm ${YP_DEPLOY_PATH}/${FWNAME}.bin >/dev/null 2>&1
   ln -s ${IMAGE}.bin ${YP_DEPLOY_PATH}/${FWNAME}.bin
   cp ddr_${IMAGETYPE}/${IMAGE}.elf ${YP_DEPLOY_PATH}
   rm ${YP_DEPLOY_PATH}/${FWNAME}.elf >/dev/null 2>&1
   ln -s ${IMAGE}.elf ${YP_DEPLOY_PATH}/${FWNAME}.elf
   printf "\n"
   printf "SUCCESS: Bulding complete. Binary copied to: ${YP_DEPLOY_PATH}\n"
   printf "\n\n"
   cleanup
   popd >/dev/null 2>/dev/null
   exit 0
else
   printf "\n"
   printf "FAIL: Bulding complete. Cannot copy binary to: ${YP_DEPLOY_PATH}\n"
   printf "\n\n"
   cleanup
   popd >/dev/null 2>/dev/null
   exit 1
fi
