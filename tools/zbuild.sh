#!/bin/bash
# (c) 2022, ibeeto, Rudolf J Streif
# Build script for Zephyr builds for Thayer Scale WeighPoint project 

# Variables Section

# List of target machines
MACHINES=("verdin-imx8mm" "verdin-imx8mp")

# List of target XIP
TXIP=("ddr" "itcm")

# List of target application images
IMAGES=("philosophers")


# Code Section

MACHINE=""
ZMACHINE=""
ZBINARY=""
IMAGE=""
SRC_PATH=""
YP_DEPLOY_PATH=""

BUILD_ENV="build"

SCRIPT_PATH="$( cd "$(dirname ${0})" >/dev/null 2>&1 ; pwd -P )"
PROJECT_PATH="$(dirname ${SCRIPT_PATH})"
ZEPHYR_PATH="${PROJECT_PATH}/zephyr"

select_machine () {
   PS3="Please choose the machine to build for: "
   select MACHINE in "${MACHINES[@]}"
   do
      YP_DEPLOY_PATH="${PROJECT_PATH}/build/deploy/images/${MACHINE}"
      case $MACHINE in
         "verdin-imx8mm")
            ZMACHINE="mimx8mm_evk"
            ZBINARY="${ZMACHINE}_itcm"
            break
            ;;
         "verdin-imx8mp")
            printf "\n"
            select XIP in "${TXIP[@]}"
            do
               [ $REPLY -ge 1 -a $REPLY -le ${#TXIP[@]} 2>/dev/null ] && break
               printf "Invalid option.\n"
            done            
            ZMACHINE="mimx8mp_evk_${XIP}"
            ZBINARY="${ZMACHINE}"
            break
            ;;
         *)
            printf "Invalid option.\n"
            ;;
      esac
   done
}

select_image () {
   PS3="Please choose the image to build: "
   select IMAGE in "${IMAGES[@]}"
   do
      [ $REPLY -ge 1 -a $REPLY -le ${#IMAGES[@]} 2>/dev/null ] && break
      printf "Invalid option.\n"
   done

   # we are currently only building Zephyr sample images (todo: change for production images)
   SRC_PATH="${ZEPHYR_PATH}/zephyr/samples/${IMAGE}"
}


printf "\n\n"
printf "BUILDING ZEPHYR IMAGE\n"
printf "=====================\n\n"

select_machine
printf "\n"
select_image
printf "\n"

# Setup build environment
source ${ZEPHYR_PATH}/.venv/bin/activate

# build
printf "Building Zephyr image...\n\n"
pushd ${ZEPHYR_PATH}/zephyr >/dev/null 2>/dev/null
west build -p always -b ${ZMACHINE} ${SRC_PATH}
if [ $? -eq 0 ]; then
   printf "\n"
   cp build/zephyr/zephyr.bin ${YP_DEPLOY_PATH}/zephyr.${ZBINARY}.bin
   printf "\n"
   printf "SUCCESS: Bulding complete.\n"
   printf "\n\n"
   popd >/dev/null 2>/dev/null
   deactivate
   exit 0
else
   printf "FAIL\n"
   popd >/dev/null 2>/dev/null
   deactivate
   exit 1
fi
