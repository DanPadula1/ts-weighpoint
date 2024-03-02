#!/bin/bash
# (c) 2022, ibeeto, Rudolf J Streif
# Build script for Yocto Project builds for Thayer Scale WeighPoint project 

# Variables Section

# List of target machines
MACHINES=("verdin-imx8mp" "verdin-imx8mm")

# List of target images
IMAGES=("core-image-weighpoint")

# List of target image types
IMAGETYPES=("production" "development" "platform sdk" "qt application sdk")


# Code Section

MACHINE=""
IMAGE=""
IMAGETYPE=""
POSTCONF=""

BUILD_ENV="build"

SCRIPT_PATH="$( cd "$(dirname ${0})" >/dev/null 2>&1 ; pwd -P )"
PROJECT_PATH="$(dirname ${SCRIPT_PATH})"
SDK_PATH="${PROJECT_PATH}/${BUILD_ENV}/deploy/sdk"
OE_PATH="${PROJECT_PATH}/layers/poky"

select_machine () {
   PS3="Please choose the machine to build for: "
   select MACHINE in "${MACHINES[@]}"
   do
      [ $REPLY -ge 1 -a $REPLY -le ${#MACHINES[@]} 2>/dev/null ] && break
      printf "Invalid option.\n"
   done
}

select_image () {
   PS3="Please choose the image to build: "
   select IMAGE in "${IMAGES[@]}"
   do
      [ $REPLY -ge 1 -a $REPLY -le ${#IMAGES[@]} 2>/dev/null ] && break
      printf "Invalid option.\n"
   done
}

select_image_type () {
   PS3="Please choose the image type to build: "
   select IMAGETYPE in "${IMAGETYPES[@]}"
   do
      case $IMAGETYPE in
         "production")
            IMAGETYPE="-prd"
	      break
	      ;;
	      "development")
            IMAGETYPE="-dev"
         break
	      ;;
	      "platform sdk")
            IMAGETYPE="-sdk"
         break
         ;;
	      "qt application sdk")
            IMAGETYPE="-qt6"
         break
	      ;;
	      *)
            printf "Invalid option.\n"
	      ;;
      esac
   done
}


printf "\n\n"
printf "BUILDING DEVICE IMAGE\n"
printf "=====================\n\n"

select_machine
printf "\n"
select_image
printf "\n"
select_image_type
printf "\n"

# Setup build environment
pushd ${PROJECT_PATH} >/dev/null 2>/dev/null
source ${OE_PATH}/oe-init-build-env ${BUILD_ENV}

# Set post configuration file
POSTCONF=`echo ${IMAGE} | cut -d '-' -f 3`
POSTCONF="conf/${POSTCONF}.conf"

# SDK is created for the development image
if [ "${IMAGETYPE}" == "-sdk" ]; then
   MACHINE="${MACHINE}" bitbake -R ${POSTCONF} -k ${IMAGE}-dev
   MACHINE="${MACHINE}" bitbake -R ${POSTCONF} -k ${IMAGE}-dev -c populate_sdk
elif [ "${IMAGETYPE}" == "-qt6" ]; then
   MACHINE="${MACHINE}" bitbake -R ${POSTCONF} -k meta-toolchain${IMAGETYPE}
else
   MACHINE="${MACHINE}" bitbake -R ${POSTCONF} -k ${IMAGE}${IMAGETYPE}
fi

popd >/dev/null 2>/dev/null

# Building complete
printf "SUCCESS: Bulding complete.\n"
printf "\n\n"

exit 0
