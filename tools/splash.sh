#!/bin/bash
#
# Convert JPEG image to image formats for u-boot
# and Linux kernel splash images.
#
[ -z $1 ] && echo "No image file provided." && exit 1

IMAGE_PATH=$1

[ ! -f ${IMAGE_PATH} ] && echo "Image file not found." && exit 1

IMAGE_DIR=`/usr/bin/dirname ${IMAGE_PATH}`
IMAGE_FILE=`/usr/bin/basename ${IMAGE_PATH}`
IMAGE_NAME=`/usr/bin/basename ${IMAGE_FILE} | /usr/bin/cut -d '.' -f 1`
IMAGE_EXT=`echo ${IMAGE_FILE} | /usr/bin/cut -d '.' -f 2 | awk '{print tolower($0)}' `

echo ${IMAGE_EXT}

[ ${IMAGE_EXT} != 'jpg' ] && [ ${IMAGE_EXT} != 'jpeg' ] && echo "Image file must be JPEG." && exit 1

IMAGE_UBOOT=${IMAGE_NAME}-uboot-splash.bmp
IMAGE_KERNEL=${IMAGE_NAME}-kernel-splash.ppm

echo "Converting ${IMAGE_NAME}" 

jpegtopnm ${IMAGE_PATH} | ppmquant 224 > /tmp/${IMAGE_NAME}.ppm
pnmnoraw /tmp/${IMAGE_NAME}.ppm > ${IMAGE_DIR}/${IMAGE_KERNEL}
echo "   >> Kernel image created: ${IMAGE_DIR}/${IMAGE_KERNEL}" 

ppmtobmp -bpp 8 /tmp/${IMAGE_NAME}.ppm > ${IMAGE_DIR}/${IMAGE_UBOOT}
echo "   >> U-boot image created: $IMAGE_UBOOT" 

rm /tmp/${IMAGE_NAME}.ppm
