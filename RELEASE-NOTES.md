![ibeeto](artwork/ibeeto-logo.png "ibeeto")



# Weighpoint Linux Operating System Stack for Thayer Scale

Release notes for the Linux operating system stack for Thayer Scale Weighpoint.

## Table of Contents

-   [Image File Name Nomenclature](#image-file-name-nomenclature)
-   [Flashing Images](#flashing-images)
    -   [Flashing on Linux Systems](#flashing-on-linux-systems)
    -   [Flashing on Windows Systems](#flashing-on-windows-systems)
-   [Release 2023-05-12](#release-2023-05-12)
    -   [FreeRTOS Application Development](#freertos-application-development)
-   [Release 2023-03-24](#release-2023-03-24)
    -   [LigHTTPd and MQTT Websockets](#lighttpd-and-mqtt-websockets)
    -   [Ethernet/IP Device Stack Integration](#ethernetip-device-stack-integration)
    -   [Profinet Device Stack Integration](#profinet-device-stack-integration)
-   [Release 2023-03-17](#release-2023-03-17)
    -   [M Core Firmware Updates](#m-core-firmware-updates)
-   [Release 2023-03-10](#release-2023-03-10)
    -   [MQTT-RPMsg Gateway](#mqtt-rpmsg-gateway)
-   [Release 2023-03-03](#release-2023-03-03)
    -   [M Core Firmware](#m-core-firmware)
-   [Release 2023-01-13](#release-2023-01-13)
    -   [Toradex Easy Installer (TEZI) Images](#toradex-easy-installer-tezi-images)
-   [Release 2023-01-02](#release-2023-01-02)
    -   [Development and Production Images](#development-and-production-images)
    -   [Weighpoint Application](#weighpoint-application)
    -   [Display Server](#display-server)
    -   [Splash Screen](#splash-screen)
    -   [Device Configuration](#device-configuration)


## Image File Name Nomenclature

Image file names follow this nomenclature:

core-image-<system>-<use>-<machine>-<timestamp>.rootfs.wic[.gz]

Where:

* `<system>`:
  * weighpoint - Image for Weighpoint System
* `<use>`:
  * prd - Image for production
  * dev - Image for development
* `<machine>`:
  * verdin-imx8mm - Image for Tordadex Verdin IMX8M Mini SoC
  * verdin-imx8mp - Image for Tordadex Verdin IMX8M Plus SoC
* `<timestamp>`:	Date and time in UTC when the image was built
* .gz: If present, indicates gzip compressed image that must be uncompressed before flashing

Compressed images, as indicated by the term *.gz* at the end of the image file name, are compressed using the *GNU Zip* compression utility. Linux systems provide the *gunzip* utility to uncompress the image:

```
gunzip core-image-<system>-<use>-<machine>-<timestamp>.rootfs.wic.gz
```

uncompresses the image *in place*, which means, that the uncompressed file replaces the compressed file.

```
gunzip -c  core-image-<system>-<use>-<machine>-<timestamp>.rootfs.wic.gz > core-image-<system>-<use>-<machine>.rootfs.wic
```

uncompresses the image to a new file and retains the compressed file.

On Windows systems the command line utiltiy [GZip for Windows](https://gnuwin32.sourceforge.net/packages/gzip.htm) can be used. If a UI utility is preferred, [7-Zip](https://www.7-zip.org/) is a good choice.

To verify images after downlaod, copying, flashing etc. md5 checksums are provided of the uncompressed and compressed images. The md5 checksum files have the file name of the respective image file with the *.md5* added.

To check an image on Linux use:

```md5sum -c core-image-<system>-<use>-<machine>-<timestamp>.rootfs.wic[.gz].md5```

If the file checks correctly the output is:

```core-image-<system>-<use>-<machine>-<timestamp>.rootfs.wic[.gz]: OK```

To check on image on Windows use:

```Get-FileHash core-image-<system>-<use>-<machine>-<timestamp>.rootfs.wic[.gz] -Algorithm MD5```

The output shows the hash of the file but you have to compare it manually to the value in the file `core-image-<system>-<use>-<machine>-<timestamp>.rootfs.wic[.gz].md5`.

If you are flashing an eMMC or a SD card it is recommended that you read out the medium again, create the checksum and compare it to the provided checksum.


## Flashing Images

### Flashing on Linux Systems
On Linux systems a compressed image can directly be flashed to an SD card using the command ling.

1. Insert your SD card into a SD card reader connected to your workstation and determine the device:

```
$ dmesg
[1627319.341421] sd 7:0:0:1: [sdb] 30228480 512-byte logical blocks: (15.5 GB/14.4 GiB)
[1627319.345545]  sdb: sdb1 sdb2
```

Look for a line similar to [1627319.341421] sd 7:0:0:1: [sdb] 30228480 512-byte logical blocks: (15.5 GB/14.4 GiB). The three letters in brackets [sdb] is the device. Dependent on how many disks your workstation has connected the device might be different.

2. Copy the image to the device:

```
gunzip -c core-image-<system>-<use>-<machine>-<timestamp>.rootfs.wic.gz | sudo dd of=/dev/<device> bs=1M  iflag=fullblock oflag=direct conv=fsync status=progress
```

Replace the placeholders `<system>`, `<use>`, `<machine>` and `<timestamp>` with the correct fields from the actual image. Also replace `<device>` with the name of the device determined in step 1.

The command then asks for your password to obtain root privileges from the system which are necessary to raw-copy to the device.

The copying process takes a while dependent and image size (development images are considerabely larger than production images) and the speed of the SD card. Once copying has completed you can remove the SD card from the reader and insert it into the SD card slot of the Verdin development board.


### Flashing on Windows Systems
On Windows systems flashing images is a multi-step process requiring a tool to uncompress the image and then another one to copy the uncompressed image to the SD card.

For the following instructions we use [7-Zip](https://www.7-zip.org/) to uncompress the image and then [Rufus](https://rufus.ie/en/) to copy the uncompressed image to the SD card.

1. Uncompress image with 7-Zip:
   * Launch 7-Zip, navigate to the image file:

      ![7-Zip Launch](artwork/7-zip-1.png "7-Zip Launch")

   * Click *Extract`:

      ![7-Zip Extract](artwork/7-zip-3.png "7-Zip Extract")

   * Click `OK` to start the process. The image will be extraced into its own folder

2. Flash the image with Rufus:
   * Insert SD card into SD card reader.

   * Launch Rufus:

      ![Rufus Launch](artwork/rufus-1.png "Rufus Launch")

     Under *Device* you can select the SD card device to flash. In most cases and if the SD card is the only removable media plugged into you workstation, Rufus will already show the correct device.

   * Click on *Select* to open the dialog to choose the file to flash:

      ![Rufus Select](artwork/rufus-2.png "Rufus Select")

      Click on *Open*.

   * Click on *Start* to initiate the flashing process. Rufus will show two warning messages. The first warning message alerts you that all data that is on the SD card will be overwritten:

      ![Rufus Warn 1](artwork/rufus-3.png "Rufus Warn 1")

   Click on *OK*. If the SD card already contains partitions Rufus will warn about that all partitions will be deleted:   

      ![Rufus Warn 2](artwork/rufus-4.png "Rufus Warn 2")

   Click on *OK*.

   * Rufus now starts flashing the SD card. Rufus displays a progress bar while it is flashing the SD card:

     ![Rufus Flashing](artwork/rufus-5.png "Rufus Flashing")


The copying process takes a while dependent and image size (development images are considerabely larger than production images) and the speed of the SD card. Once copying has completed you can remove the SD card from the reader and insert it into the SD card slot of the Verdin development board.

## Release 2023-05-12

### FreeRTOS Application Development
This release adds tooling for FreeRTOS application development using VSCode including debugging from within VSCode using Segger J-Link debug probes.

## Release 2023-03-24

### LigHTTPd and MQTT Websockets
This release integrates the web server LigHTTPd together with a sample web application that connects to the Mosquitto MQTT server using websockets. The sample web application is automatically loaded into the browser when given the hostname (*ts-weighpoint*, if the DHCP server of the network resolves hostnames received by clients) or alternatively the IP address.

### Ethernet/IP Device Stack Integration
This release integrates the OpENer Ethernet/IP device stack developed by Rockwell Automation and released as open source. In addition to the shared libraries for runtime and header files for development there is a sample device adapter called *OpENer* to demonstrate the functionality. The sample application is only installed in the development image. The production image does not include it but only the runtime libraries.

### Profinet Device Stack Integration
This release integrates the Profinet device stack developed by RT-Labs and released as open source. In addition to the shared libraries for runtime and header files for development there is a sample device adapter called *pn_dev* to demonstrate the functionality. The sample application is only installed in the development image. The production image does not include it but only the runtime libraries.


## Release 2023-03-17

### M Core Firmware Updates
The M core firmware has been substanially extended to be able to send messages to and receive messages from a CAN bus.


## Release 2023-03-10

### MQTT-RPMsg Gateway
This release adds the MQTT-RPMsg Gateway to the Weighpoint system. The gateway accepts MQTT messages on one MQTT topic (default `tswp/rproc/tx`) and forwards them verbatim to the remote processor (M core) via RPMsg. In return it receives messages from the remote processor (M core) and publishes them to another MQTT topic (default `tswp/rproc/rx`). The gateway is started as a systemd service when the system boots.


## Release 2023-03-03

### M Core Firmware
This release adds building and executing the M7 core firmware based on FreeRTOS. The M7 core firmware is integrated into building the image files for the Verdin modules. The firmware is started on boot by the u-boot bootloader. The current firmware establishes an RPMsg channel with the A53 core. Linux applications can communicate with the firmware through a tty device.


## Release 2023-01-13

### Toradex Easy Installer (TEZI) Images
This release adds the creation of images suitable for use with the Toradex Easy Installer (TEZI). TEZI is preinstalled on all Toradex modules and facilitates flashing of the on-module eMMC with customer production images. This release updates the build system so that it is capable of creating TEZI image files. It also includes instructions on how to use TEZI images to flash Verdin modules from a USB drive.

Also included are detailed instructions on how set up an NGINX web server to serve TEZI images to modules connected on the same network as the server. Additionally, configuration for the Linux Zeroconf server Avahi is provided. Avahi enables Verdin modules with TEZI to discover the TEZI image installation feed on the web server without any user interaction.


## Release 2023-01-02

This is the first release of the operating system stack for Weighpoint.

### Development and Production Images
This release provides production and development images. See section *Image File Name Nomeclature* above for image naming conventions.

Production and development images differ as follows:

* Production images do not include development tools, headers and static libraries.
* Production images disable logins from serial and virtual terminals.
* Production images require keys for SSH login. The keys are preprogrammed for the *root* user.

### Weighpoint Application
After to operating system boot process has completed the Weighpoint application is automatically started. For this release the application is simply an analog clock that consumes the entire screen. Because of the screen's form factor the clock is shown as an oval rather than a circle. The actual Weighpoint application has to take the screen's aspect ratio into consideration.

The analog clock is a Qt demo application.

Should the Weighpoint application crash for any reason the system attempts to restart it automatically.

### Display Server
The system uses *Weston*, the reference implementation of the *Wayland* protocol, as display server. Applications talk to Weston using the Wayland protocol. Weston then renders the application's viewports to the screen and dispatches events received from input devices to applications.

Before the Weighpoint application is started Weston is started in *kiosk* mode. Kiosk mode means than a single application occupies the entire screen. There are no title and status bars and no application launchers.

### Splash Screen
A splash screen with the Thayer logo is shown during startup. However, the Verdin SoMs initialize the Linux framebuffer after about 8s to 9s into the boot process. Shortly thereafter the Weighpoint application starts. Hence, the splash screen is only show for a short period of time.

### Device Configuration

1. Touch Screen
   
   The touch screen uses the Linux event input system. Touch events can be processed by application programs using `libinput`. That is the default for Qt application. Development images contain the utility `evtest` which allows testing of the touch screen from a terminal:

   ```
   # evtest /dev/input/event2
   Input driver version is 1.0.1
   Input device ID: bus 0x3 vendor 0xeef product 0xc002 version 0x111
   Input device name: "eGalax Inc. eGalaxTouch P80H60 0804 v00_T1 k01_200"
   Supported events:
     Event type 0 (EV_SYN)
     Event type 1 (EV_KEY)
       Event code 330 (BTN_TOUCH)
     Event type 3 (EV_ABS)
       Event code 0 (ABS_X)
         Value  10715
         Min        0
         Max    16383
         Resolution      78
       Event code 1 (ABS_Y)
         Value   5414
         Min        0
         Max    16383
         Resolution     104
       Event code 47 (ABS_MT_SLOT)
         Value      3
         Min        0
         Max        9
       Event code 53 (ABS_MT_POSITION_X)
         Value      0
         Min        0
         Max    16383
         Resolution      78
       Event code 54 (ABS_MT_POSITION_Y)
         Value      0
         Min        0
         Max    16383
         Resolution     104
       Event code 57 (ABS_MT_TRACKING_ID)
         Value      0
         Min        0
         Max    65535
     Event type 4 (EV_MSC)
       Event code 5 (MSC_TIMESTAMP)
   Properties:
     Property type 1 (INPUT_PROP_DIRECT)
   Testing ... (interrupt to exit)
   Event: time 1672796212.166108, type 3 (EV_ABS), code 47 (ABS_MT_SLOT),    value 0
   Event: time 1672796212.166108, type 3 (EV_ABS), code 57    (ABS_MT_TRACKING_ID), value 19
   Event: time 1672796212.166108, type 3 (EV_ABS), code 53    (ABS_MT_POSITION_X), value 5634
   Event: time 1672796212.166108, type 3 (EV_ABS), code 54    (ABS_MT_POSITION_Y), value 4450
   Event: time 1672796212.166108, type 1 (EV_KEY), code 330 (BTN_TOUCH),    value 1
   Event: time 1672796212.166108, type 3 (EV_ABS), code 0 (ABS_X), value 5634
   Event: time 1672796212.166108, type 3 (EV_ABS), code 1 (ABS_Y), value 4450
   Event: time 1672796212.166108, type 4 (EV_MSC), code 5 (MSC_TIMESTAMP),    value 0
   Event: time 1672796212.166108, -------------- SYN_REPORT ------------
   Event: time 1672796212.170093, type 4 (EV_MSC), code 5 (MSC_TIMESTAMP),    value 5100
   ```
   The program generates output when the screen is touched. The driver supports multi-touch. The number of simultaneous touches the driver can recognize is dependent on the hardware. The number of slots indicate the number of simultaneous touches. In the example above, it's 10.

2. USB Devices

   The system recognizes common USB devices such as human interface device (keyboard, mice, etc.) and USB flash drives automatically. USB flash drives are automatically mounted to a subdirectory in `/media`. The name of the subdirectory corresponds to the system device name e.g. `sda1` for the first partition of the first drive.

3. Network Devices

   The Verdin Ethernet ports and CAN ports are automatically detected and supported by the networking subsystem. If the Verdin module is equipped with WiFi, it will be detected too.

   Network devices can be listed with:

   ```
   # ifconfig -a
   can0: flags=128<NOARP>  mtu 16
        unspec 00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-00  txqueuelen 10  (UNSPEC)
        RX packets 0  bytes 0 (0.0 B)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 0  bytes 0 (0.0 B)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
        device interrupt 37  

   can1: flags=128<NOARP>  mtu 16
           unspec 00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-00  txqueuelen 10  (UNSPEC)
           RX packets 0  bytes 0 (0.0 B)
           RX errors 0  dropped 0  overruns 0  frame 0
           TX packets 0  bytes 0 (0.0 B)
           TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
           device interrupt 38  
   
   eth0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
           inet 192.168.4.250  netmask 255.255.255.0  broadcast 192.168.4.255
           inet6 fe80::8cbb:b362:19b0:8b4  prefixlen 64  scopeid 0x20<link>
           inet6 2600:8801:8d00:2b14:4e1d:5394:959a:f3ab  prefixlen 64  scopeid 0x0<global>
           ether 00:14:2d:7f:b6:36  txqueuelen 1000  (Ethernet)
           RX packets 3587  bytes 813146 (794.0 KiB)
           RX errors 0  dropped 0  overruns 0  frame 0
           TX packets 85  bytes 10736 (10.4 KiB)
           TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
   
   eth1: flags=4099<UP,BROADCAST,MULTICAST>  mtu 1500
           ether 00:14:2d:6f:b6:36  txqueuelen 1000  (Ethernet)
           RX packets 0  bytes 0 (0.0 B)
           RX errors 0  dropped 0  overruns 0  frame 0
           TX packets 0  bytes 0 (0.0 B)
           TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
           device interrupt 53  
   
   lo: flags=73<UP,LOOPBACK,RUNNING>  mtu 65536
           inet 127.0.0.1  netmask 255.0.0.0
           inet6 ::1  prefixlen 128  scopeid 0x10<host>
           loop  txqueuelen 1000  (Local Loopback)
           RX packets 170  bytes 12652 (12.3 KiB)
           RX errors 0  dropped 0  overruns 0  frame 0
           TX packets 170  bytes 12652 (12.3 KiB)
           TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
   ```

   Linux treats CAN devices as network devices through its *Socket CAN* subsystem. That allows simple configuration and use of CAN devices from user space programs.

4. Hardware Clock

   Verdin systems provide a hardware clock, also commonly referred to as real-time clock or wall clock. If a battery is provided the hardware clock retains time across power cycles.

   The system automatically synchronizes the hardware clock with network time if it is connected to the Internet and a time server is accessible.

   The time of the hardwware clock is maintained in UTC. Local time should be set by using a timezone specifier.

   The command `timedatectl` can be used to interact with the system clock:

   ```
   # timedatectl
        Local time: Wed 2023-01-04 01:52:47 UTC
           Universal time: Wed 2023-01-04 01:52:47 UTC
                 RTC time: Wed 2023-01-04 01:52:47
                Time zone: UTC (UTC, +0000)
        System clock synchronized: yes
              NTP service: active
          RTC in local TZ: no
   ```

   To set the timezone:

   ```
   # timedatectl set-timezone America/Los_Angeles
   ```
  
   To list all available timezones:

   ```
   # timedatectl list-timezones
   ```

5. Analog/Digital Converters

   The Verdin IMX8M Plus modules provide 4 ADC through the Texas Instruments TLA2024 chip. Each ADC is a separate device: `/dev/verdin-adc1`, `/dev/verdin-adc2`, `/dev/verdin-adc3` amd `/dev/verdin-adc4`/

   In its simplest application the raw voltage of an ADC can be read using:

   ```
   # cat /dev/verdin-adc1
   1803
   ```

   In this case the input of ADC1 is connected to 1.8V. The ADC have 12-bit precision.