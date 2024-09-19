![ibeeto](artwork/ibeeto-logo.png "ibeeto")

<font size="5"><b>Thayer Scale WeighPoint Yocto Project Build System</b></font>

Yocto Project meta data and build environment setup for the Thayer Scale WeighPoint system based on Toradex Verdin IMX8MM and Verdin IMX8MP System-on-Modules (SoM).

# Table of Contents

- [Table of Contents](#table-of-contents)
- [History](#history)
- [User Setup](#user-setup)
  - [Generating a new SSH key pair](#generating-a-new-ssh-key-pair)
  - [Adding ibeeto Gitlab to your SSH configuration](#adding-ibeeto-gitlab-to-your-ssh-configuration)
  - [Adding your SSH key to ssh-agent](#adding-your-ssh-key-to-ssh-agent)
  - [Adding your SSH key to your ibeeto Gitlab account](#adding-your-ssh-key-to-your-ibeeto-gitlab-account)
  - [Testing your SSH connection](#testing-your-ssh-connection)
- [Workstation Setup](#workstation-setup)
  - [Debian and Ubuntu](#debian-and-ubuntu)
  - [Fedora](#fedora)
  - [OpenSuSE](#opensuse)
- [Cloning the Repository](#cloning-the-repository)
- [Building](#building)
  - [Build Configuration](#build-configuration)
  - [Building with the Build Script](#building-with-the-build-script)
  - [Directly Building with BitBake](#directly-building-with-bitbake)
- [Booting the Target](#booting-the-target)
  - [Booting from SD Card](#booting-from-sd-card)
  - [Logging In](#logging-in)
    - [Logging in via Serial Console](#logging-in-via-serial-console)
      - [Toradex Verdin Development Board](#toradex-verdin-development-board)
      - [Carrier Board with Serial Console Connector](#carrier-board-with-serial-console-connector)
    - [Logging in via SSH](#logging-in-via-ssh)
- [Build System Layout](#build-system-layout)
  - [Upstream Layers](#upstream-layers)
  - [Custom Layers](#custom-layers)
    - [meta-thayerscale-distro](#meta-thayerscale-distro)
- [System Configuration](#system-configuration)
  - [Users and Passwords](#users-and-passwords)
  - [User Automatic Login](#user-automatic-login)
  - [SSH Configuration](#ssh-configuration)
  - [Network configuration](#network-configuration)
    - [Wireless Networks](#wireless-networks)
    - [Bluetooth](#bluetooth)
  - [Boot Media Configuration and Creation](#boot-media-configuration-and-creation)
  - [Media Automounting](#media-automounting)
  - [Hardware Clocks](#hardware-clocks)
- [Hardware configuration](#hardware-configuration)
  - [I2C Bus](#i2c-bus)
- [Root File System Configuration](#root-file-system-configuration)
- [Package Management](#package-management)
  - [Querying Installed Packages](#querying-installed-packages)
  - [Installing Packages](#installing-packages)
  - [Removing Installed Packages](#removing-installed-packages)
  - [Upgrading Installed Packages](#upgrading-installed-packages)
- [Application Development](#application-development)
- [Software Development Kit (SDK)](#software-development-kit-sdk)
- [Toradex Easy Installer (TEZI)](#toradex-easy-installer-tezi)
  - [Installing Images with TEZI](#installing-images-with-tezi)
  - [Preparing a USB Drive with TEZI Images](#preparing-a-usb-drive-with-tezi-images)
  - [Restoring TEZI](#restoring-tezi)
  - [Image Feeds](#image-feeds)
    - [**Manually Adding the Image Feed to TEZI**](#manually-adding-the-image-feed-to-tezi)
    - [**Using Zeroconf to Detect the Image Feed on a Local Network**](#using-zeroconf-to-detect-the-image-feed-on-a-local-network)
    - [**Automatic Image Installation**](#automatic-image-installation)
- [FreeRTOS Firmware Image for M Core](#freertos-firmware-image-for-m-core)
  - [Building with the FreeRTOS Build Script](#building-with-the-freertos-build-script)
  - [Weighpoint FreeRTOS Firmware](#weighpoint-freertos-firmware)
  - [Remote Processor Messaging](#remote-processor-messaging)
  - [Message Types](#message-types)
  - [CAN Bus](#can-bus)
  - [CAN Bus Testing](#can-bus-testing)
  - [CAN Troubleshooting](#can-troubleshooting)
  - [FreeRTOS Application Development](#freertos-application-development)
- [MQ Telemetry Transport (MQTT)](#mq-telemetry-transport-mqtt)
  - [Weighpoint MQTT Topics](#weighpoint-mqtt-topics)
  - [Message Broker Security](#message-broker-security)
  - [MQTT-RPMsg Gateway](#mqtt-rpmsg-gateway)
    - [MQTT-RPMsg Gateway Message Definitions and Examples](#mqtt-rpmsg-gateway-message-definitions-and-examples)
      - [Init Message](#init-message)
      - [Echo Message](#echo-message)
      - [CAN Send Message](#can-send-message)
      - [CAN Receive Message](#can-receive-message)
      - [CAN Receive Buffer Message](#can-receive-buffer-message)
  - [MQTT Web Application](#mqtt-web-application)
    - [Usage](#usage)
    - [Development](#development)
- [Additional System Components](#additional-system-components)
  - [OpENer](#opener)
  - [Profinet](#profinet)
  - [Software Updater](#software-updater)

# History

Version     | Date       | Author             | Description
----------- | ---------- | ------------------ | -------------------------------------------
1.0         | 2022/10/25 | Rudolf J Streif    | Initial Version
1.1         | 2023/01/10 | Rudolf J Streif    | Restructured Layout
1.2         | 2023/01/11 | Rudolf J Streif    | Added TEZI Section
1.3         | 2023/01/13 | Rudolf J Streif    | Added TEZI Server
1.4         | 2023/03/03 | Rudolf J Streif    | Firmware integration, move from Zephyr to FreeRTOS
1.5         | 2023/03/10 | Rudolf J Streif    | MQTT-RPMsg Gateway
1.6         | 2023/03/17 | Rudolf J Streif    | M Core Application: CAN Integration
1.7         | 2023/03/21 | Rudolf J Streif    | Updates for M Core Application Development, MQTT Web Application
1.8         | 2023/03/22 | Rudolf J Streif    | Integration of OpENer and Profinet
1.9         | 2023/05/11 | Rudolf J Streif    | Moved FreeRTOS Application Development to its own [README-FREERTOS](docs/README-FREERTOS.md)
2.0         | 2023/11/29 | Rudolf J Streif    | Updated RPMsg messages to include a newline character at the end for tokenization

# User Setup

For the Yocto Build System to be able to download source repositories from this Gitlab server you need to add SSH keys to your Gitlab user account. Below you find basic instructions on how to generate a key pair, add it to your Gitlab user account, and configure your Linux workstation. If you are interested in more detailed instructions, refer to the [Gitlab Documentation](https://docs.gitlab.com/ee/ssh/).

## Generating a new SSH key pair

We recommend that you use ED25519 keys as they are more secure and use a faster algorithm. A modern Linux distribution should be able to create ED25519 keys.

1. Open a terminal window on your Linux workstation.

2. Create your ED25519 key pair with:

   ```bash
   ssh-keygen -t ed25519 -C "email@example.com"
   ```

   If you cannot create an ED25519 key pair or prefer RSA keys create you RSA key pair with

    ```bash
   ssh-keygen -t rsa -b 4096 -C "email@example.com"
   ```

   The `-t` flag determines the key type; the `-b` flag specifies the key length for RSA keys; and the `-C` flag adds a comment to your key allowing you to distinguish your keys.

3. Next, ssh-keygen will prompt you to input a file path to save your SSH key pair to. Either accept the suggestion or enter your own file name. It is recommended that you store you keys in `~/.ssh`.

4. Now ssh-keygen will ask you if you want to secure your key with a password. This will cause ssh to ask for the password when the key is used. It is best practice to use a password but it is not required. If you don't want to use a password simply press `Enter` twice.

## Adding ibeeto Gitlab to your SSH configuration

To tell ssh what key to use when accessing the ibeeto Gitlab server you need to add it your `~/.ssh/config` file. Add the following lines to the file (replace <keyfile> with the name of your keyfile):

```bash
Host gitlab.ibeeto.com
    Preferredauthentications publickey
    IdentityFile ~/.ssh/<keyfile>
```

## Adding your SSH key to ssh-agent

ssh-agent is a service that stores and provides keys to ssh. If you are using a key without password protection and have added it to your ssh configuration you do not need to setup ssh-agent. If your key is password protected then it is recommended that you use ssh-agent otherwise ssh through the Yocto Project build system will ask you to enter the password for you key every time it needs to access the ibeeto Gitlab server.

1. Start the ssh-agent in the background:

   ```bash
   eval "$(ssh-agent -s)"
   ```

   To start ssh-agent each time you log into your workstation add the above line to your `~/.bashrc` file.

2. Add your SSH private key to ssh-agent (replace <keyfile> with the name of your keyfile):

   ```bash
   ssh-add ~./ssh/<keyfile>
   ```

## Adding your SSH key to your ibeeto Gitlab account

1. Copy your **public** SSH key to the clipboard. You can open the file with the public key (`~/.ssh/<keyfile>.pub`) in a graphical editor and selecting and copying the entire contents to the clip board. Alternatively you can use `xclip` to copy the file to the clipboard (xclip package must be installed on your workstation):

   ```bash
   xclip -sel clip < ~/.ssh/<keyfile>.pub
   ```

2. Add your public SSH key to your ibeeto GitLab account by clicking your avatar in the upper right corner and selecting **Preferences**. From there on, navigate to **SSH Keys** and paste your public key in the box in the **Key** section. If you created the key with a comment, this will appear under **Title**. If not, give your key an identifiable title, and click Add key.

If you manually copied your public SSH key from a graphical editor ensure that you copied the entire key starting with `ssh-ed25519` (or `ssh-rsa`) and ending with your email address.

## Testing your SSH connection

To test the SSH connection with your keys simply type:

```bash
ssh -T git@gitlab.ibeeto.com
```

If your keys are set up correctly then the ibeeto GitLab server responds with:

```bash
Welcome to GitLab, @<username>!
```

The placeholder <username> is replaced with your actual user name.

# Workstation Setup

The Yocto Project build system requires certain software packages to be installed on your workstation. The list and name of the packages depends on the Linux distribution you are using on your workstation.

## Debian and Ubuntu

For Debian and Ubuntu run the following command to install the software packages required for building:

```bash
$ sudo apt install gawk wget git diffstat unzip texinfo gcc build-essential chrpath \
  socat cpio python3 python3-pip python3-pexpect xz-utils debianutils iputils-ping \
  python3-git python3-jinja2 libegl1-mesa libsdl1.2-dev pylint3 xterm python3-subunit \
  mesa-common-dev zstd liblz4-tool
```

If you want to also build the Yocto Project documentation and manuals run the following command to
add the necessary software packages:

```bash
sudo apt install make python3-pip inkscape texlive-latex-extra
sudo pip3 install sphinx sphinx_rtd_theme pyyaml
```

## Fedora

For Fedora run the following command to install the software packages required for building:

```bash
$ sudo dnf install gawk make wget tar bzip2 gzip python3 unzip perl patch diffutils diffstat git \
  cpp gcc gcc-c++ glibc-devel texinfo chrpath ccache perl-Data-Dumper perl-Text-ParseWords \
  perl-Thread-Queue perl-bignum socat python3-pexpect findutils which file cpio python python3-pip \
  xz python3-GitPython python3-jinja2 SDL-devel xterm rpcgen mesa-libGL-devel perl-FindBin \
  perl-File-Compare perl-File-Copy perl-locale zstd lz4
```

If you want to also build the Yocto Project documentation and manuals run the following command to
add the necessary software packages:

```bash
sudo dnf install make python3-pip which inkscape texlive-fncychap
sudo pip3 install sphinx sphinx_rtd_theme pyyaml
```

## OpenSuSE

For OpenSuSE run the following commands to install the software packages required for building:

```bash
$ sudo zypper install python gcc gcc-c++ git chrpath make wget python-xml diffstat makeinfo python-curses \
  patch socat python3 python3-curses tar python3-pip python3-pexpect xz which python3-Jinja2 Mesa-libEGL1 \
  libSDL-devel xterm rpcgen Mesa-dri-devel zstd lz4
$ sudo pip3 install GitPython
```

If you want to also build the Yocto Project documentation and manuals run the following command to
add the necessary software packages:

```bash
sudo zypper install make python3-pip which inkscape texlive-fncychap
sudo pip3 install sphinx sphinx_rtd_theme pyyaml
```

# Cloning the Repository

In you home directory, or another directory of your choice, create a `thayer` subdirecotry and clone the repository:

```bash
mkdir -p ~/thayer
cd ~/thayer
git clone git@gitlab.ibeeto.com:thayer/ts-weighpoint.git
cd ts-weighpoint
git submodule update --init --recursive
```

After you cloned the repository once you can update it with:

```bash
cd ~/thayer/ts-weighpoint
git pull
```

# Building

We have added a build script to simplify kicking off a build providing interactive choices for the target system, the target image and the target image type. This is the most convenient way to get started quickly.

If you are familiar with the Yocto Project you can of course directly source your build environment to your liking and run BitBake.

Either way, you need about 100 GB of storage on your workstation to hold the source downloads and the build artifacts.

## Build Configuration

A build is configured by providing a target system or target machine, a target image and a target image type. Currently these choices are available:

- Target Machine
  - `verdin-imx8mm` - Toradex Verdin IMX8MM SoM with NXP i.MX8 M Mini SoC
  - `verdin-imx8mp` - Toradex Verdin IMX8MP SoM with NXP i.MX8 M Plus SoC

- Target Image
  - `core-image-weighpoint` - Image for WeighPoint system

- Target Image Type
  - `production` - Image for production deployment
  - `development` - Image for development (additional tools for development)
  - `sdk` - SDK installer for host system based on `development` image

The build script walks you through the options by presenting selections for machine, image and image type. If you choose to use BitBake directly you have to set the machine by setting the `MACHINE` variable in `conf/local.conf` (or specify `MACHINE` on the command line) of your build environment and provide the target image to build. Please see below in section [Directly Building with BitBake](README.md#Directly_Building_with_BitBake).

For details on how to build and work with development images please refer to section [Software Development Kit (SDK)](README.md#Software_Development_Kit_(SDK)).

## Building with the Build Script

The build script provides an interactive menu for configuring the build. Follow the instructions to start building with the build script.

1. Change to the directory where you have cloned the repository into:

   ```bash
   cd ~/thayer/ts-weighpoint
   ```

2. Invoke the build script:

   ```bash
   tools/build.sh
    ```

   The script presents you with an interactive menu:

   ```bash
   BUILDING DEVICE IMAGE
   
   =====================
   
   1) verdin-imx8mm
   2) verdin-imx8mp
   Please choose the machine to build for: 1

   1) core-image-weighpoint
   Please choose the image to build: 1

   1) production
   2) development
   3) sdk
   Please choose the image type to build: 2

   [...]
   ```

Once the build has finished you can find the images for the target board in the directory `build/deploy/images/<machine>`.

## Directly Building with BitBake

Follow the instructions below to source a build environment and to kick off your build.

1. First change to the directory where you have cloned the repository into:

   ```bash
   cd ~/thayer/ts-weighpoint
   ```

2. Source the build environment:

   ```bash
   source poky/oe-init-build-env build
   ```

3. Start the build:

   ```bash
   MACHINE="<machine>" bitbake -k core-image-<image>
   ```

   Where `<machine>` is one of the machine configurations and `<image>` is one of the target images.

Once the build has finished you can find the images for the target board in the directory `build/deploy/images/<machine>`.

# Booting the Target

## Booting from SD Card

To boot the target from a SD card you need a card with at least 4 GB capacity. As it is a boot device the entire drive will be reformatted and any data on it will be lost.

1. Insert your SD card into a SD card reader connected to your workstation and determine the device:

   ```bash
   $ dmesg
   [1627319.341421] sd 7:0:0:1: [sdb] 30228480 512-byte logical blocks: (15.5 GB/14.4 GiB)
   [1627319.345545]  sdb: sdb1 sdb2
   ```

   Look for a line similar to `[1627319.341421] sd 7:0:0:1: [sdb] 30228480 512-byte logical blocks: (15.5 GB/14.4 GiB)`. The three letters in brackets `[sdb]` is the device. Dependent on how many disks your workstation has connected the device might be different. For a workstation with one system disk it typically is `sdb`.

2. Copy the image to the device:

   ```bash
   cd ~/thayer/ts-weighpoint
   sudo tools/mkbootdisk.sh
   ```

   The script guides you through the process. Make sure that you specify the correct device, as determined by the first step.

3. Insert the SD card into the SD socket on the target and start the target. The target should detect the SD card a bootable device and first boot the bootloader u-boot and then Linux.

    If you have a serial console connected it shows the boot log:

   ```bash

   U-Boot SPL 2022.04-6.0.0+git.00f84bd784c4 (Oct 04 2022 - 11:37:01 +0000)
   DDRINFO: start DRAM init
   DDRINFO: DRAM rate 4000MTS
   Training FAILED
   Quad die, dual rank failed, attempting dual die, single rank configuration.
   DDRINFO: start DRAM init
   DDRINFO: DRAM rate 4000MTS
   DDRINFO:ddrphy calibration done
   DDRINFO: ddrmix config done
   SEC0:  RNG instantiated
   Normal Boot
   WDT:   Started watchdog@30280000 with servicing (60s timeout)
   Trying to boot from BOOTROM
   Find img info 0x&4802d400, size 888
   Download 916480, Total size 917024
   NOTICE:  BL31: v2.6(release):lf_v2.6-gc6a19b1a35
   NOTICE:  BL31: Built : 06:37:22, Jun  7 2022
   
   U-Boot 2022.04-6.0.0+git.00f84bd784c4 (Oct 04 2022 - 11:37:01 +0000)
   
   CPU:   i.MX8MP[8] rev1.1 1600 MHz (running at 1200 MHz)
   CPU:   Industrial temperature grade (-40C to 105C) at 25C
   Reset cause: POR
   DRAM:  4 GiB
   Core:  89 devices, 23 uclasses, devicetree: separate
   WDT:   Started watchdog@30280000 with servicing (60s timeout)
   MMC:   FSL_SDHC: 1, FSL_SDHC: 2
   Loading Environment from MMC... OK
   In:    serial@30880000
   Out:   serial@30880000
   Err:   serial@30880000
   Model: Toradex 0063 Verdin iMX8M Plus Quad 4GB IT V1.1A
   Serial#: 07321142
   Carrier: Toradex Verdin Development Board V1.1D, Serial# 10996019
   Setting variant to nonwifi
   Net:   eth1: ethernet@30be0000, eth0: ethernet@30bf0000 [PRIME]
   Normal Boot
   Hit any key to stop autoboot:  0
   switch to partitions #0, OK
   mmc1 is current device
   Scanning mmc 1:1...
   Found U-Boot script /boot.scr
   5964 bytes read in 2 ms (2.8 MiB/s)
   
   ## Executing script at 50280000
   
   Loading DeviceTree: imx8mp-verdin-nonwifi-dev.dtb
   88803 bytes read in 2 ms (42.3 MiB/s)
   120 bytes read in 1 ms (117.2 KiB/s)
   Applying Overlay: verdin-imx8mp_native-hdmi_overlay.dtbo
   2219 bytes read in 2 ms (1.1 MiB/s)
   Applying Overlay: verdin-imx8mp_lt8912_overlay.dtbo
   3165 bytes read in 2 ms (1.5 MiB/s)
   Applying Overlay: verdin-imx8mp_spidev_overlay.dtbo
   561 bytes read in 1 ms (547.9 KiB/s)
   11628990 bytes read in 126 ms (88 MiB/s)
   Bootargs: root=PARTUUID=8a26eda4-02 ro rootwait console=tty1 console=ttymxc2,115200 consoleblank=0 earlycon
      Uncompressing Kernel Image
   
   ## Flattened Device Tree blob at 50200000
   
      Booting using the fdt blob at 0x50200000
      Loading Device Tree to 00000000ffac8000, end 00000000ffb00fff ... OK
   
   Starting kernel ...
   
   [    0.000000] Booting Linux on physical CPU 0x0000000000 [0x410fd034]
   [    0.000000] Linux version 5.15.40-0+git.eb8d060d4360 (oe-user@oe-host) (aarch64-weighpoint-linux-gcc (GCC) 12.2.0, GNU ld (GNU Binutils) 2.392
   [    0.000000] Machine model: Toradex Verdin iMX8M Plus on Verdin Development Board
   [    0.000000] efi: UEFI not found.
   [    0.000000] earlycon: ec_imx6q0 at MMIO 0x0000000030880000 (options '')
   [    0.000000] printk: bootconsole [ec_imx6q0] enabled
   
   [...]
   
   ts-weighpoint login:
   ```

## Logging In

### Logging in via Serial Console

#### Toradex Verdin Development Board

The Toradex Verdin Development Board provides a USB-C debug connector. The connector is labeled `X66` on the board. Refer to the illustration to locate the connector on the board:

![verdin-dev-board](artwork/verdin-dev-board-layout.png "Verdin Development Board")

The debug functions are provided through an FTDI FT4232HL device. On a Linux system the FT4232HL can be enumerated using:

   ```bash
   $ dmesg | grep FTDI
   [...]
   [29375.139936] ftdi_sio 7-1.4.2:1.0: FTDI USB Serial Device converter detected
   [29375.140348] usb 7-1.4.2: FTDI USB Serial Device converter now attached to ttyUSB0
   [29375.141986] ftdi_sio 7-1.4.2:1.1: FTDI USB Serial Device converter detected
   [29375.142312] usb 7-1.4.2: FTDI USB Serial Device converter now attached to ttyUSB1
   [29375.143930] ftdi_sio 7-1.4.2:1.2: FTDI USB Serial Device converter detected
   [29375.144310] usb 7-1.4.2: FTDI USB Serial Device converter now attached to ttyUSB2
   [29375.145918] ftdi_sio 7-1.4.2:1.3: FTDI USB Serial Device converter detected
   [29375.146311] usb 7-1.4.2: FTDI USB Serial Device converter now attached to ttyUSB3
   [...]
   ```

The device provides four debug ports `ttyUSB0` through `ttyUSB3`. The port numbering 0 through 3 apply only if there is no other ttyUSB devices connected to the system prior to connecting the development board's debug port. Otherwise the numbering shifts accordingly.

The four debug devices are:

- ttyUSB0: GPIO
  - Bit 0: Force Off
  - Bit 1: Reset (same function as Reset button SW1)
  - Bit 2: Power Button (same function as On/Off button SW2)
  - Bit 3: Recovery (same function as Recovery button SW3)
- ttyUSB1: JTAG
- ttyUSB2: Cortex-M4/M7 Console
- ttyUSB3: Cortex-A53 Console

The WeighPoint Linux system software stack runs on the Cortex-A53 cores. To access the console with the terminal program use the device `/dev/ttyUSB3`.

Use a serial terminal program such as `screen` or `minicom` to connect to the device:

   ```bash
   $ screen /dev/ttyUSB3 115200
   weighpoint login: root
   root@ts-weighpoint:~#
   ```

There is no password for `root`.

To exit `screen` type `CTRL-A K` and then `y`.

#### Carrier Board with Serial Console Connector

To log in using the serial console you need to connect a FTDI 3.3V USB-to-UART adapter to the serial console port on the device. You need to make sure that your adapter is a 3.3V version. Using a 5V version will destroy the SoC. You can find these adapters on Amazon: <https://www.amazon.com/gp/product/B06ZYPLFNB>. These adapters have the following pinout:

1. Black - GND
2. Brown - CTS
3. Red - 5V
4. Orange - TxD
5. Yellow - RxD
6. Green - RTS

**Note:** Make sure that you use a 3.3V FTDI USB-to-UART adapater. Using a 5V version will destroy the SoC. You can use a voltmeter to verify that you have the correct adapter. On a 3.3V adapter CTS, TxD, RxD and RTS will measure 3.3V against GND.

The location of the console port connector is dependent on the carrier board. The connector pinout is also dependent on the carrier board. Only the following 3 connections are required:

1. RXD
2. TXD
3. GND

Connect the pins on the cable to the appropriate pins on the serial console connector on the device and then plug the USB A connector into a USB port on your development system. To determine to what serial device the adapter is attached to type `dmesg` in a terminal window of your development system:

   ```bash
   
   $ dmesg
   [...]
   [208661.324842] usb 7-1.4.4: New USB device found, idVendor=0403, idProduct=6001, bcdDevice= 6.00
   [208661.324846] usb 7-1.4.4: New USB device strings: Mfr=1, Product=2, SerialNumber=3
   [208661.324848] usb 7-1.4.4: Product: TTL232R-3V3
   [208661.324850] usb 7-1.4.4: Manufacturer: FTDI
   [208661.324851] usb 7-1.4.4: SerialNumber: FTAJYUQ8
   [208661.327902] ftdi_sio 7-1.4.4:1.0: FTDI USB Serial Device converter detected
   [208661.327923] usb 7-1.4.4: Detected FT232RL
   [208661.331988] usb 7-1.4.4: FTDI USB Serial Device converter now attached to ttyUSB0
   
   ```

In this example the adapter is attached to `/dev/ttyUSB0`. Use a serial terminal program such as `screen` or `minicom` to connect to the device:

   ```bash
   
   $ screen /dev/ttyUSB0 115200
   weighpoint login: root
   root@ts-weighpoint:~#
   
   ```

There is no password for `root`.

To exit `screen` type `CTRL-A K` and then `y`.

### Logging in via SSH

The device is configured to obtain an IP address via DHCP using the wired Ethernet port. The device identifies itself as `weighpoint` to the DHCP server. To determine if the server resolves the address correctly you can ping the device:

   ```bash
   
   $ ping weighpoint
   PING weighpoint (192.168.4.167) 56(84) bytes of data.
   64 bytes from 192.168.4.167: icmp_seq=1 ttl=64 time=1.46 ms
   64 bytes from 192.168.4.167: icmp_seq=2 ttl=64 time=1.44 ms
   64 bytes from 192.168.4.167: icmp_seq=3 ttl=64 time=1.47 ms
   64 bytes from 192.168.4.167: icmp_seq=4 ttl=64 time=1.51 ms
   ^C
   --- 192.168.4.167 ping statistics ---
   4 packets transmitted, 4 received, 0% packet loss, time 3005ms
   rtt min/avg/max/mdev = 1.442/1.470/1.508/0.023 ms
   
   ```

If pinging the device does not work correctly because of the address resolution you might need to look at your networking equipment's DHCP list.

The SSH server on the device is configured to only allow login using RSA keys. Keys for the `root` user have been pre-configured at build time. For logging in with ssh use

   ```bash
   ssh -o IdentitiesOnly=yes -o StrictHostKeyChecking=no -i build/deploy/keys/root-sshkey root@<target-ip>
   ```

For details on SSH configuration for the device refer to section **SSH Configuration** below.

# Build System Layout

The build system is entirely self-contained in a single directory `ts-weighpoint` that contains all the necessary Yocto Project tools and layers as well as the build environment itself.

The subdirectories are:

- `artwork`: Images used for documentation
- `build`: Build environment
- `docs`: Documentation files
- `firmware` : Firmware build for M core
- `integration` : Host integration files for TEZI (see TEZI chapter)
- `layers`: Yocto Project meta data layers
- `tools`: Integration and convenience tools and scripts

The toplevel directory contains these files:

- `README.md`: Instructions (this file)
- `RELEASE-NOTES.md`: Release notes

## Upstream Layers

The `layers` subdirectory contains the following upstream layers. Upstream layers are retrieved from different source to build the target images.

- `meta-freescale`: Metadata layer for Freescale SoC support provided by Freescale (NXP)
- `meta-freescale-3rd-party`: Metadata layer for Freescale SoC support provided by other vendors
- `meta-freescale-distro`: Metadata layer provided by Freescale for distribution support
- `meta-openembedded`: Metadata layer for additional software packages
- `meta-qt6`: Metadata layer for Qt6
- `meta-toradex-bsp-common`: Metadata layer common to all Toradex devices
- `meta-toradex-demos`: Metadata layer containing Toradex demos
- `meta-toradex-distro`: Metadata layer for Tordex distribution configuration
- `meta-toradex-nxp`: Metadata layer for Toradex devices based on NXP SoC
- `poky`: Yocto project core

## Custom Layers

### meta-thayerscale-distro

This layer is the Thayer Scale distribution layer. It provides the settings for the `ts-weighpoint` distribution (`conf/distro/ts-weighpoint.conf`), recipes for software adaptations as well as the definitions for the target images. For example, the recipe for the WeighPoint development target image is `recipes-core/images/core-image-weighpoint-dev.bb`.

The layer is meant to be a container for all of the application recipes for the Thayer Scale software. For this purpose the layer has a subdirectory `recipes-application` in which the recipe meta-data for the applications is organized into application-specific subdirectories. See [Application Developement](README.md#Application_Development) below for details.

# System Configuration

## Users and Passwords

The build system creates all the default users for system services etc. That of course also includes the login for the `root` user. If you want to change the password for the `root` user edit the variable `ROOT_PASSWORD` in the file `build/conf/weighpoint.conf`.

You can add additional users to your system by editing the variable `NEWUSERS` in the file `build/conf/weighpoint.conf`. The variable contains a space-delimited list of `username:password:groups`. `groups` is a comma-delimited list of additional groups to add the user to.

System users are created by setting the password to `<system>` in the `username:password:groups` list. A system user has no home directory and login is disabled.

A daemon user is similar to a system user but has a home directory. To create a daemon user set the password to `<daemon>` in the `username:password:groups` list.

## User Automatic Login

A non-priviledged user account can be set up for the system to automatically log and run commands. This user is set with the variable `AUTO_LOGIN_USER` in the file `build/conf/weighpoint.conf`. The user account specified by this variable must be one of the user accounts configured with the variable `NEWUSERS`.

If after logging into the system needs to run any commands they can be added to the file `profile.<user>` where `<user>` is the name of the user configured for automatic login. The file resides in `meta-thayerscale-distro/recipes-core/images/files`. The content of the file is appended verbatim to the `.profile` file in the user's home directory.

## SSH Configuration

The build system can configure SSH login with RSA key pairs for users. You can control for what user accounts you want to create SSH access with keys by editing the variable `SSH_USERS` in the file `build/conf/weighpoint.conf`. The variable is a space-delimited list of user names. If you add a user name to the list you need to make sure that is has previously been created (see `NEWUSERS` above).

The build system stores the key pairs for each user in the directory `build/deploy/keys`. The key files are named `<username>-sshkey` for the private key and `<username>-sshkey.pub` for the public key.

The OpenSSH server is installed on the target system. On an incoming connection on port 22 systemd launches the OpenSSH server automatically. You can test the SSH connection to the target for the root user with:

   ```bash
   ssh -o IdentitiesOnly=yes -o StrictHostKeyChecking=no -i build/deploy/keys/<user>-sshkey <user>@<target-ip>
   ```

Replace `<target-ip>` with the actual IP address of your target and `<user>` with the actual user name.

## Network configuration

### Wireless Networks

Connections to wireless networks are handled by *Network Manager*. You can use the Network Manager command line interface `nmcli` to manage connections to wireless networks.

To use WiFi you need to either have a Verdin module with WiFi or a USB WiFi adapter needs to be plugged into a USB port.

To obtain a list of wireless networks in range use:

   ```bash
   root@ts-weighpoint:~# nmcli d wifi
   IN-USE  SSID                   MODE   CHAN  RATE        SIGNAL  BARS  SECURITY
           IBEETO-HQ-ADMIN        Infra  1     405 Mbit/s  95      ****  WPA2
   
   -       IBEETO-HQ-ENG          Infra  1     405 Mbit/s  94      ****  WPA2     
           IBEETO-HQ-COMM         Infra  1     405 Mbit/s  89      ****  WPA2       
           IBEETO-HQ-GUEST        Infra  1     405 Mbit/s  89      ****  --       
           IBEETO-HQ-ADMIN        Infra  10    405 Mbit/s  70      ***   WPA2     
           IBEETO-HQ-ENG          Infra  10    405 Mbit/s  69      ***   WPA2       
           IBEETO-HQ-COMM         Infra  10    405 Mbit/s  67      ***   WPA2     
           IBEETO-HQ-GUEST        Infra  10    405 Mbit/s  66      ***   --     
           IBEETO-HQ-GUEST        Infra  6     270 Mbit/s  55      **    --       
           IBEETO-HQ-ENG          Infra  6     270 Mbit/s  54      **    WPA2     
           IBEETO-HQ-ADMIN        Infra  6     270 Mbit/s  50      **    WPA2     
           IBEETO-HQ-COMM         Infra  6     270 Mbit/s  32      **    WPA2     
   ```

The wireless networks are listed in order of signal strength. If the device is currently connected to one or more wireless networks the *IN-USE* column shows a *\** next to the connected wireless network.

To connect to a wireless network use `nmcli d wifi connect <ssid> password <secret>`:

   ```bash
   root@ts-weighpoint:~# nmcli d wifi connect IBEETO-HQ-ENG password <secret>
   IPv6: ADDRCONF(NETDEV_UP): mlan0: link is not ready
   mwifiex_sdio mmc0:0001:1: info: trying to associate to 'IBEETO-HQ-ENG' bssid f0:9f:c2:3a:ed:df
   mwifiex_sdio mmc0:0001:1: info: associated to bssid f0:9f:c2:3a:ed:df successfully
   IPv6: ADDRCONF(NETDEV_CHANGE): mlan0: link becomes ready
   mwifiex_sdio mmc0:0001:1: CMD_RESP: cmd 0x10f error, result=0x2
   Device 'mlan0' successfully activated with '2e5eb25b-38cd-432e-99da-c22dd1f7e291'.
   ```

Network Manager stores connection information in connection files named `<ssid>.nmconnection` in the directory `/etc/NetworkManager/system-connections`. The password is stored in clear text in the file. Hence it is mandatory that the files are owned by *root* and the access permissions are set to *0600*. When using nmcli ownership and permissions are set correctly. If you create connection files manually using an editor then you have to set ownership and permissions accordingly. Network Manager ignores connection files with incorrect ownership and/or permissions.

If you mistype a password and the connection fails Network Manager still creates the connection file with the incorrect password. To correct it you have to remove the connection file first because Network Manager ignores the password provided with the command line when a connection file for a connection is present. You can use nmcli to delete a connection: `nmcli c delete <connection>` where *<connection>* is the ssid of the wireless network.

### Bluetooth

Verdin modules with WiFi support also provide Bluetooth.

The module attaches to the BlueZ Bluetooth stack via `hci0` on startup:

   ```bash
   root@ts-weighpoint:~# hciconfig
   hci0:   Type: Primary  Bus: SDIO
           BD Address: 48:E7:DA:FE:EF:56  ACL MTU: 1021:7  SCO MTU: 120:6
           DOWN
           RX bytes:952 acl:0 sco:0 events:43 errors:0
           TX bytes:638 acl:0 sco:0 commands:43 errors:0
   ```

The utility `bluetoothctl` can be used to control BlueZ from the command line. The example scans for nearby Bluetooth devices, discoveres a *Lenovo YOGA Mouse*, and connects to it:

   ```bash
   root@ts-weighpoint:~# bluetoothctl
   Agent registered
   [CHG] Controller 48:E7:DA:FE:EF:56 Pairable: yes
   [bluetooth]# pairable on
   Changing pairable on succeeded
   [bluetooth]# scan on
   Discovery started
   [CHG] Controller AA:AA:AA:AA:AA:AA Discovering: yes
   [NEW] Device F2:6A:3E:3D:5B:EA Lenovo YOGA Mouse
   [CHG] Device F2:6A:3E:3D:5B:EA RSSI: -64
   [bluetooth]# connect F2:6A:3E:3D:5B:EA
   Attempting to connect to F2:6A:3E:3D:5B:EA
   [CHG] Device F2:6A:3E:3D:5B:EA Connected: yes
   Connection successful
   [Lenovo YOGA Mouse]#
   [NEW] Primary Service (Handle 0x8920)
           /org/bluez/hci0/dev_F2_6A_3E_3D_5B_EA/service0008
           00001801-0000-1000-8000-00805f9b34fb
           Generic Attribute Profile
   [NEW] Characteristic (Handle 0x0a38)
           /org/bluez/hci0/dev_F2_6A_3E_3D_5B_EA/service0008/char0009
           00002a05-0000-1000-8000-00805f9b34fb
           Service Changed
   [NEW] Descriptor (Handle 0xbeb4)
           /org/bluez/hci0/dev_F2_6A_3E_3D_5B_EA/service0008/char0009/desc000b
           00002902-0000-1000-8000-00805f9b34fb
           Client Characteristic Configuration
   [NEW] Primary Service (Handle 0x2e30)
           /org/bluez/hci0/dev_F2_6A_3E_3D_5B_EA/service000c
           0000180a-0000-1000-8000-00805f9b34fb
           Device Information
   [NEW] Characteristic (Handle 0x0a38)
           /org/bluez/hci0/dev_F2_6A_3E_3D_5B_EA/service000c/char000d
           00002a29-0000-1000-8000-00805f9b34fb
           Manufacturer Name String
   [NEW] Characteristic (Handle 0x0a38)
           /org/bluez/hci0/dev_F2_6A_3E_3D_5B_EA/service000c/char000f
           00002a26-0000-1000-8000-00805f9b34fb
           Firmware Revision String
   [NEW] Characteristic (Handle 0x0a38)
           /org/bluez/hci0/dev_F2_6A_3E_3D_5B_EA/service000c/char0011
           00002a50-0000-1000-8000-00805f9b34fb
           PnP ID
   [NEW] Primary Service (Handle 0x68c0)
           /org/bluez/hci0/dev_F2_6A_3E_3D_5B_EA/service0013
           0000180f-0000-1000-8000-00805f9b34fb
           Battery Service
   [NEW] Characteristic (Handle 0x0a38)
           /org/bluez/hci0/dev_F2_6A_3E_3D_5B_EA/service0013/char0014
           00002a19-0000-1000-8000-00805f9b34fb
           Battery Level
   [NEW] Descriptor (Handle 0xbeb4)
           /org/bluez/hci0/dev_F2_6A_3E_3D_5B_EA/service0013/char0014/desc0016
           00002902-0000-1000-8000-00805f9b34fb
           Client Characteristic Configuration
   [NEW] Primary Service (Handle 0x94b0)
           /org/bluez/hci0/dev_F2_6A_3E_3D_5B_EA/service0017
           00001530-1212-efde-1523-785feabcd123
           Vendor specific
   [NEW] Characteristic (Handle 0x0a38)
           /org/bluez/hci0/dev_F2_6A_3E_3D_5B_EA/service0017/char0018
           00001532-1212-efde-1523-785feabcd123
           Vendor specific
   [NEW] Characteristic (Handle 0x0a38)
           /org/bluez/hci0/dev_F2_6A_3E_3D_5B_EA/service0017/char001a
           00001531-1212-efde-1523-785feabcd123
           Vendor specific
   [NEW] Descriptor (Handle 0xbeb4)
           /org/bluez/hci0/dev_F2_6A_3E_3D_5B_EA/service0017/char001a/desc001c
           00002902-0000-1000-8000-00805f9b34fb
           Client Characteristic Configuration
   [CHG] Device F2:6A:3E:3D:5B:EA UUIDs: 00001530-1212-efde-1523-785feabcd123
   [CHG] Device F2:6A:3E:3D:5B:EA UUIDs: 00001800-0000-1000-8000-00805f9b34fb
   [CHG] Device F2:6A:3E:3D:5B:EA UUIDs: 00001801-0000-1000-8000-00805f9b34fb
   [CHG] Device F2:6A:3E:3D:5B:EA UUIDs: 0000180a-0000-1000-8000-00805f9b34fb
   [CHG] Device F2:6A:3E:3D:5B:EA UUIDs: 0000180f-0000-1000-8000-00805f9b34fb
   [CHG] Device F2:6A:3E:3D:5B:EA UUIDs: 00001812-0000-1000-8000-00805f9b34fb
   [CHG] Device F2:6A:3E:3D:5B:EA ServicesResolved: yes
   [CHG] Device F2:6A:3E:3D:5B:EA WakeAllowed: yes
   [CHG] Device F2:6A:3E:3D:5B:EA Modalias: usb:v17EFp608Ad0001
   [Lenovo YOGA Mouse]# info F2:6A:3E:3D:5B:EA
   Device F2:6A:3E:3D:5B:EA (random)
           Name: Lenovo YOGA Mouse
           Alias: Lenovo YOGA Mouse
           Appearance: 0x03c2
           Icon: input-mouse
           Paired: no
           Trusted: no
           Blocked: no
           Connected: yes
           WakeAllowed: yes
           LegacyPairing: no
           UUID: Vendor specific           (00001530-1212-efde-1523-785feabcd123)
           UUID: Generic Access Profile    (00001800-0000-1000-8000-00805f9b34fb)
           UUID: Generic Attribute Profile (00001801-0000-1000-8000-00805f9b34fb)
           UUID: Device Information        (0000180a-0000-1000-8000-00805f9b34fb)
           UUID: Battery Service           (0000180f-0000-1000-8000-00805f9b34fb)
           UUID: Human Interface Device    (00001812-0000-1000-8000-00805f9b34fb)
           Modalias: usb:v17EFp608Ad0001
           RSSI: -64
           Battery Percentage: 0x64 (100)
   [bluetooth]# trust F2:6A:3E:3D:5B:EA
   [CHG] Device F2:6A:3E:3D:5B:EA Trusted: yes
   Changing F2:6A:3E:3D:5B:EA trust succeeded
   ```

## Boot Media Configuration and Creation

The build system automatically creates complete images for the boot medium. The boot medium can either be a SD card that is plugged into the SD card socket of the Verdin Development Board (or other carrier board if equipped with a SD card slot) or the on-board eMMC. The storage space on the boot medium is divided into several partitions. The partition layout is defined by configuration files in the directory `meta-thayerscale-distro/wic`.

These files are processed by the  *Openembedded Image Creator (WIC)*. What configuration file WIC uses to create the boot medium is determined by the variable `WKS_FILE`. This variable is commonly set in a machine configuration file. However, it can also be set in `build/conf/local.conf`. For example `tswp-imx-imx-boot-bootpart.wks.in` contains the configuration for WeighPoint systems:

   ```bash
   # short-description: Create SD card image with a boot partition
   
   # long-description
   
   # Create an image that can be written onto a SD card using dd for use
   
   # with i.MX SoC family
   
   # It uses u-boot + other binaries gathered together on imx-boot file
   
   #
   
   # The disk layout used is
   
   # - ---------- -------------- --------------
   
   # | | imx-boot |     boot     |    rootfs    |
   
   # - ---------- -------------- --------------
   
   # ^ ^          ^              ^              ^
   
   # | |          |              |              |
   
   # 0 |        8MiB          72MiB          72MiB + rootfs + IMAGE_EXTRA_SPACE (default 10MiB)
   
   # ${IMX_BOOT_SEEK} 32 or 33kiB, see reference manual
   
   #
   
   part u-boot --source rawcopy --sourceparams="file=imx-boot" --ondisk mmcblk --no-table --align ${IMX_BOOT_SEEK}
   part /boot --source bootimg-partition --ondisk mmcblk --fstype=vfat --label boot --active --align 8192 --size 64
   part / --source rootfs --ondisk mmcblk --fstype=ext4 --label root --align 8192
   
   bootloader --ptable msdos
   ```

The WIC configuration file as also referred to as a *kickstart file*. It has its origins in the RedHat Linux operating system installation automation. Details on the file format and the OE/YP specific extensions can be found at [OpenEmbedded Kickstart Reference](https://docs.yoctoproject.org/ref-manual/kickstart.html).

A partition is defined by the `part` keyword followed by a list of parameters:

- `<mount point>` - the path of the mount point, or no entry if the partition is not mounted (`u-boot` is reserved for the boot loader and not a mount point)
- `--source` - the name of the source plugin:
  - `rawcopy` - plugin to byte-copy image to the partition
  - `bootimg-partition` - plugin to create a boot partition with specific content
  - `rootfs` - plugin to create a root file system partition
- `--ondisk` or `--ondrive` - create partition on a particluar disk
- `--use-uuid` - create a random uuid to identify the partition for mounting independent of device name
- `--uuid` - specifiy the partition UUID
- `--fstype <file system type>` - file system type, valid values are `btrfs`, `erofs`, `ext2`, `ext3`, `ext4`, `squashfs`, `swap`, `vfat`
- `--label <partition label>` - partition label
- `--align <alignment boundary>` - partion block alignment boundary in kiB
- `--fixed-size <size>` - exact size of the partition in MiB
- `--size <size>` - minimum size of the partition in MiB, WIC will increase the partition size if the content is larger than `<size>`

*Note:* The `bootloader` entry defines the partition table scheme. In this case the scheme is `msdos` (Master Boot Record (MBR)).

*Note:* `size` and `fixed-size` are mutually exclusive and cannot be used together.

*Note:* `use-uuid` and `uuid` are mutually exclusive and cannot be used together.

*Note:* The u-boot image it located in the `u-boot` partition which must exactly start at the `${IMX_BOOT_SEEK}` boundary otherwise the SoC will not be able to correctly load and execute it. This partition also must not have a file system as the SoC's *primary image loader (PIL)* cannot read file systems. The PIL is located in the SoC's boot ROM. For i.MX8M SoC `${IMX_BOOT_SEEK}` is 32kiB.

*Note:* If a *mount point* has been provided, WIC adds the partition to `/etc/fstab` automatically. Mount options for the file system is set to *defaults*. You can specify different mount options by adding the `--fsoptions "<mount options>"` to the list of parameters. `<mount options>` is a free-from string and must be enclosed in quotes. WIC copies the string verbatim into `/etc/fstab`.

## Media Automounting

The system automatically mounts media block devices e.g. USB thumb drives.

The mount points are: /media/sd`\<drive>\<partition>`

The first `\<drive>` plugged into a USB port is `a`, the second drive plugged in is `b`, etc.

The first `\<partition>` of a drive is 1, etc. However, only partitions with valid file systems are mounted. Valid file system types are ext2, ext3, ext4, fat, vfat.

## Hardware Clocks

Hardware clocks, also commonly referred to as real-time clocks (RTC), keep the "wall clock" time while the system is powered off and the kernel cannot maintain the system time. Hardware clock are powered from a battery so they keep running while the system is powered down. When the system boots the system time gets restored from the hardware clock.

The Verdin SoM have a built-in hardware clock that is powered when the SoM is powere on. To maintain time while the SoM is powered off, 3V battery can power the RTC through pin 249 on the X0 SODIMM connector. This battery can be rechargeable, however the SoM does not provide a charging circuit. That must be added to the carrier board as the battery itself.

The Verdin SoM restores the system time from the RTC on bootup. The RTC is updated automatically from the system time if the system has been updated, either manually or using network time.

When the system is connected to a network and the Internet it sets its system time automatically from a time server using Network Time Protocol (NTP). Once the system time is set the RTCs are synchronized. The RTC time is always kept in UTC time zone. The system time can be set to a local time zone.

System and hardware clocks can be controlled with the Linux command `timedatectl`. Simply invoking

   ```bash
   root@ts-weighpoint:~# timedatectl
                  Local time: Wed 2022-10-25 20:54:28 UTC
              Universal time: Wed 2022-10-25 20:54:28 UTC
                    RTC time: Wed 2022-10-25 20:54:23
                   Time zone: Universal (UTC, +0000)
   System clock synchronized: no
                 NTP service: active
             RTC in local TZ: no
   ```

displays the current status of the system clock and the hardware clock. Using

   ```bash
   root@ts-weighpoint:~# timedatectl set-timezone "America/Los_Angeles"
   ```

sets the system timezone (in the example above the timezone is set to Pacific time):

   ```bash
   root@ts-weighpoint:~# timedatectl
                  Local time: Wed 2022-10-25 14:06:28 PDT
              Universal time: Wed 2022-10-25 21:06:28 UTC
                    RTC time: Wed 2022-10-25 21:06:24
                   Time zone: America/Los_Angeles (PDT, -0700)
   System clock synchronized: yes
                 NTP service: active
             RTC in local TZ: no
   ```

Please note that changing the timezone only affects the system time. The time of the hardware clock remains in UTC. While the hardware clock can be set to a different timezone it is recommended to keep it at UTC.

For list of timezones use:

   ```bash
   root@ts-weighpoint:~# timedatectl list-timezones
   Africa/Abidjan
   Africa/Algiers
   Africa/Bissau
   Africa/Cairo
   Africa/Casablanca
   [...]
   ```

If the Verdin module is not connected to a network and cannot obtain the time from a time server, date and time can be set manually:

   ```bash
   root@ts-weighpoint:~# timedatectl set-ntp false
   root@ts-weighpoint:~# timedatectl set-time "2022-10-15 11:34:56"
   ```

The first command disables time NTP synchronization. As long as NTP synchronization is enabled, setting the time manually is diallowed.

Hardware clocks can be manipulated directly using the `hwclock` command.

The following reads the default hardware clock that is used to set the system time:

   ```bash
   root@ts-weighpoint:~# hwclock -r
   2022-10-25 14:14:51.107313-07:00
   ```

Please note that the output is adjusted for the local time zone. The clock itself maintains the time in UTC.

To update the hardware clock with the current system time:

   ```bash
   root@ts-weighpoint:~# hwclock -w
   ```

To set the system time from the hardware clock:

   ```bash
   root@ts-weighpoint:~# hwclock -s
   ```

The `hwclock` command allows using a specific hardware clock device by specifying the `-f` parameter:

   ```bash
   root@ts-weighpoint:~# hwclock -r -f /dev/rtc0
   2022-103-25 14:22:43.983579-07:00
   ```

The `-f` parameter can be used with all `hwclock` subcommands: `-r`, `-w` and `-s`.

# Hardware configuration

## I2C Bus

The Linux i2c-tools package is installed on the system and the tools can be used to examine the i2c buses, probe devices as well as read and write registers of connected i2c devices.

There is only one active i2c bus on the system which is accessible through the `/dev/i2c-3` device:

   ```bash
   root@ts-weighpoint:~# i2cdetect -l
   i2c-0   i2c             30a20000.i2c                            I2C adapter
   i2c-1   i2c             30a30000.i2c                            I2C adapter
   i2c-2   i2c             30a40000.i2c                            I2C adapter
   i2c-3   i2c             30a50000.i2c                            I2C adapter
   ```

I2C bus `i2c-0` is on the SoM. The other three I2C buses are on the Verdin Development board.

To list the devices on the `i2c-0` bus:

   ```bash
   root@ts-weighpoint:~# i2cdetect 0
   WARNING! This program can confuse your I2C bus, cause data loss and worse!
   I will probe file /dev/i2c-0.
   I will probe address range 0x08-0x77.
   Continue? [Y/n]
        0  1  2  3  4  5  6  7  8  9  a  b  c  d  e  f
   00:                         -- -- -- -- -- -- -- --
   10: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   20: -- -- -- -- -- UU -- -- -- -- -- -- -- -- -- --
   30: -- -- UU -- -- -- -- -- -- -- -- -- -- -- -- --
   40: -- -- -- -- -- -- -- -- -- UU -- -- -- -- -- --
   50: UU -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   60: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   70: -- -- -- -- -- -- -- --
   ```

The connected devices are at these addresses:

- 0x25 - NXP PCA9450b Power Management IC (PMIC)
- 0x32 - Epson RX8130 Real Time Clock (RTC)
- 0x49 - TI ADS1015 Analog/Digital Converter (ADC)
- 0x50 - ST 24C02 EEPROM on MIPI DSI Display Adapter

List of devices connected to the `i2c-1` bus:

  ```bash
   root@ts-weighpoint:~# i2cdetect 1
   WARNING! This program can confuse your I2C bus, cause data loss and worse!
   I will probe file /dev/i2c-1.
   I will probe address range 0x08-0x77.
   Continue? [Y/n]
        0  1  2  3  4  5  6  7  8  9  a  b  c  d  e  f
   00:                         -- -- -- -- -- -- -- --
   10: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   20: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   30: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   40: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   50: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   60: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   70: -- -- -- -- -- -- -- --
   ```

There are no devices connected to the `i2c-1` bus.

  ```bash
   root@ts-weighpoint:~# i2cdetect 2
   WARNING! This program can confuse your I2C bus, cause data loss and worse!
   I will probe file /dev/i2c-2.
   I will probe address range 0x08-0x77.
   Continue? [Y/n]
        0  1  2  3  4  5  6  7  8  9  a  b  c  d  e  f
   00:                         -- -- -- -- -- -- -- --
   10: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   20: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   30: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   40: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   50: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   60: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   70: -- -- -- -- -- -- -- --
   ```

There are no devices connected to the `i2c-1` bus.

  ```bash
   root@ts-weighpoint:~# i2cdetect 3
   WARNING! This program can confuse your I2C bus, cause data loss and worse!
   I will probe file /dev/i2c-3.
   I will probe address range 0x08-0x77.
   Continue? [Y/n]
        0  1  2  3  4  5  6  7  8  9  a  b  c  d  e  f
   00:                         -- -- -- -- -- -- -- --
   10: -- -- -- -- -- -- -- -- -- -- UU -- -- -- -- --
   20: -- UU -- -- -- -- -- -- -- -- -- -- -- -- -- --
   30: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   40: UU -- -- -- -- -- -- -- UU UU -- -- -- -- -- UU
   50: -- -- -- -- -- -- -- UU -- -- -- -- -- -- -- --
   60: -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
   70: -- -- -- -- -- -- -- --
   ```

The connected devices are at these addresses:

- 0x1a - Nuvoton NAU8822 Audio Codec
- 0x21 - NXP PCAL6416 GPIO Expander
- 0x2c - TI SN65DSI84 LVDS Bridge (only if enabled)
- 0x40 - TI INA219 Hardware Monitor
- 0x48 - Lontium LT8912B HDMI Bridge
- 0x49 - Unknown
- 0x4f - TI TMP75C Temperature Sensor
- 0x50 - ST 24C02 EEPROM on MIPI DSI Display adapter (only if enabled)
- 0x57 - ST 24C02 EEPROM on Carrier Board

When the `i2c-detect` tool shows `UU` instead of the address it indicates that device probing was skipped because a kernel driver is currently controlling the device.

# Root File System Configuration

The recipes in `meta-thayerscale-distro\recipes-core\images` define various configurations for the target root file system by selecting what software packages are installed.

The recipes for the images in the directory are:

- `core-image-weighpoint-dev.bb`: Development image for WeighPoint device
- `core-image-weighpoint-prd.bb`: Production image for WeighPoint device

These are the image recipes that are built by the Yocto Project build system either by using the build script or by directly invoking Bitbake with the image name.

Production and development images include a base configuration file that contains settings and software packages that are common between them:

- `core-image-weighpoint-base.inc`: Common configuration for WeighPoint image

All base image include files include a common configuration for Thayer Scale images:

- `core-image-thayerscale-base.inc`: Common configuration for Thayer Scale images

To add software packages to the development and production images use the following variables that are defined by the image recipes:

- Image `core-image-weighpoint-dev.bb`: `IMAGE_INSTALL_WEIGHPOINT_DEV`
- Image `core-image-weighpoint-prd.bb`: `IMAGE_INSTALL_WEIGHPOINT_PRD`

To add software packages to development and production images alike you can use these variables defined by the include files:

- Include file `core-image-weighpoint-base.inc`: `IMAGE_INSTALL_WEIGHPOINT`

# Package Management

The build system assembles the root file system using the Red Hat Package Manager (RPM). The RPM package manager is also installed on the target's root file system for package maintenance.

## Querying Installed Packages

To query the package database for all installed packages use:

   ```bash
   root@ts-weighpoint:~# rpm -qa
   busybox-udhcpc-1.35.0-r0.armv8a
   ldconfig-2.36-r0.armv8a
   update-alternatives-opkg-0.5.0-r0.armv8a
   libc6-2.36-r0.armv8a
   busybox-1.35.0-r0.armv8a
   kernel-5.15.40-0+git.eb8d060d4360-5.15.40+git0+eb8d060d43-r0.verdin_imx8mm
   libz1-1.2.12-r0.armv8a
   libgcc1-12.2.0-r0.armv8a
   libstdc++6-12.2.0-r0.armv8a
   libsmartcols1-2.38.1-r0.armv8a
   libblkid1-2.38.1-r0.armv8a
   update-rc.d-0.8-r0.noarch
   kernel-module-x-tables-5.15.40-0+git.eb8d060d4360-5.15.40+git0+eb8d060d43-r0.verdin_imx8mm
   
   [output shortened]
   ```

The packages are listed in order of the package hashes. To list them alphabetically:

  ```bash
   root@ts-weighpoint:~# rpm -qa | sort
   acl-2.3.1-r0.armv8a
   acl-dev-2.3.1-r0.armv8a
   adwaita-icon-theme-symbolic-42.0-r0.noarch
   alsa-conf-1.2.7.2-r0.armv8a_mx8mm
   alsa-state-0.2.0-r5.verdin_imx8mm
   alsa-state-dev-0.2.0-r5.verdin_imx8mm
   alsa-states-0.2.0-r5.verdin_imx8mm
   alsa-topology-conf-1.2.5.1-r0.noarch
   alsa-ucm-conf-1.2.7.2-r0.noarch
   alsa-utils-1.2.7-r0.armv8a_mx8mm
   alsa-utils-aconnect-1.2.7-r0.armv8a_mx8mm
   alsa-utils-alsactl-1.2.7-r0.armv8a_mx8mm
   alsa-utils-alsaloop-1.2.7-r0.armv8a_mx8mm
   alsa-utils-alsamixer-1.2.7-r0.armv8a_mx8mm
   
   [output shortened]
   ```

To look for a package containing a certain string:

   ```bash
   root@ts-weighpoint:~# rpm -qa | grep base | sort
   base-files-3.0.14-r89.verdin_imx8mm
   base-files-dev-3.0.14-r89.verdin_imx8mm
   base-passwd-3.5.52-r0.armv8a
   base-passwd-dev-3.5.52-r0.armv8a
   gstreamer1.0-plugins-base-1.20.0.imx-r0.armv8a_mx8mm
   gstreamer1.0-plugins-base-adder-1.20.0.imx-r0.armv8a_mx8mm
   gstreamer1.0-plugins-base-alsa-1.20.0.imx-r0.armv8a_mx8mm
   gstreamer1.0-plugins-base-app-1.20.0.imx-r0.armv8a_mx8mm
   gstreamer1.0-plugins-base-apps-1.20.0.imx-r0.armv8a_mx8mm
   gstreamer1.0-plugins-base-audioconvert-1.20.0.imx-r0.armv8a_mx8mm
   gstreamer1.0-plugins-base-audiomixer-1.20.0.imx-r0.armv8a_mx8mm
   gstreamer1.0-plugins-base-audiorate-1.20.0.imx-r0.armv8a_mx8mm
   gstreamer1.0-plugins-base-audioresample-1.20.0.imx-r0.armv8a_mx8mm
   
   [output shortened]
   ```

## Installing Packages

Packages can be installed locally using their RPM package file (ending in .rpm). A package file can be copied to the target using sftp. The RPM package manager does not download from a remote server. In fact, it does not have the capability to do so.

For example, to install the `xz-doc` package use sftp to copy it over the network. The package file is `build/deploy/rpm/armv8a/xz-doc-5.2.6-r0.armv8a.rpm`.

On the target system execute:

   ```bash
   root@ts-weighpoint:~# rpm -qa | grep xz
   xz-5.2.6-r0.armv8a
   xz-dev-5.2.6-r0.armv8a
   root@ts-weighpoint:~# rpm -i xz-doc-5.2.6-r0.armv8a.rpm
   root@ts-weighpoint:~# rpm -qa | grep xz
   xz-5.2.6-r0.armv8a
   xz-dev-5.2.6-r0.armv8a
   xz-doc-5.2.6-r0.armv8a.rpm
   ```

For illustration purposes the first command lists all packages that have `xz` in their name. The second command installs the package and the third validates the installation.

## Removing Installed Packages

Installed packages can be removed from the system using the `rpm -e <packagename>` syntax:

  ```bash
   root@ts-weighpoint:~# rpm -qa | grep xz
   xz-5.2.6-r0.armv8a
   xz-dev-5.2.6-r0.armv8a
   xz-doc-5.2.6-r0.armv8a.rpm
   root@ts-weighpoint:~# rpm -e xz-doc
   root@ts-weighpoint:~# rpm -qa | xz
   xz-5.2.6-r0.armv8a
   xz-dev-5.2.6-r0.armv8a
   ```

## Upgrading Installed Packages

Installed packages can be upgraded using the `rpm -U <packagename>` syntax:

  ```bash
   root@ts-weighpoint:~# rpm -U xz-doc-5.2.6-r0.armv8a
   root@ts-weighpoint:~# rpm -qa | grep xz
   xz-dev-5.2.6-r0.armv8a
   xz-doc-5.2.6-r0.armv8a
   xz-5.2.6-r0.armv8a
   ```

If the package is not yet installed, upgrading works the same as installing. If an older version of the package is installed, upgrading installs the new version provided with the package file. If the same version is already installed, upgrading is aborted. If a newer version is already installed, in which case it would be a downgrade, `rpm` aborts and asks to be restarted with the `-f` option to force the downgrade.

# Application Development

To add new applications to the build system two items are required:

- Application Source Code
- Application Build System Recipe

The latter provides instructions to the build system on how to obtain, build, install and package the former. The place for the recipe is inside the build system in the `recipes-application` of the `meta-thayerscale-disto` layer. The application source code can reside pretty much anywhere and in any form that is supported by the Yocto Project build system. For active application development it is best to use a Git repository on Git server that the build system can access to download the sources from.

Applications can be developed in essentially any programming language including interpreter and bytecode languages such as Python or Java.

# Software Development Kit (SDK)

This section describes how to use the Yocto Project build system to create a software development kit (SDK) only. The document [README-SDK](docs/README-SDK.md) explains the usage of the SDK.

The SDK consists of two parts:

- Development image for the target system
- Development environment for the development host system

You can build both pieces at once with the *build.sh* script:

1. Change to the directory where you have cloned the repository into:

   ```bash
   cd ~/thayer/ts-weighpoint
   ```

2. Invoke the build script:

   ```bash
   tools/build.sh
   ```

   The script presents you with an interactive menu:

  ```bash
   BUILDING DEVICE IMAGE
   =====================
   
   1) verdin-imx8mm
   2) verdin-imx8mp
   Please choose the machine to build for: 1
   
   1) core-image-weighpoint
   Please choose the image to build: 1
   
   1) production
   2) development
   3) sdk
   Please choose the image type to build: 3
   
   [...]
   ```

To build the SDK you have to select *sdk* as the image type. After you have entered the image type the script will first build the target image and then the SDK for the development host system. This might take quite some time in particular if this is the first time you are building an image. After the build has successfully finished the build system places the target imagre into the directory `build/deploy/images/<machine>` and the SDK installer into the directory `build/deploy/sdk`.

The SDK installer is a self-contained shell script named `<distribution>-<host system>-<target image>-<target architecture>-toolchain-<version>.sh`:

- `<distribution>` - the name of the distribution e.g. *weighpoint*
- `<host system>` - the host system type the SDK is built for, always *glibc-X86_64*
- `<target image`> - the name of the target image you have specified for building
- `<target architecture>` - the CPU architecture of the target machine, for the i.MX8 Socs it is `armv8a`
- `<version>` - SDK version number

For distribution of an SDK you need to provide the following to your developers:

- SDK installer as determined above e.g. `weighpoint-glibc-x86_64-core-image-weighpoint-dev-armv8a-toolchain-0.0.1.sh.
- The document [README-SDK](docs/README-SDK.md) with instructions for SDK usage.

# Toradex Easy Installer (TEZI)

Toradex Easy Installer (TEZI) is a small Linux system that can run entirely in RAM so that the internal flash (eMMC) can be erased, repartioned, formatted, and written. All Toradex modules have TEZI preinstalled on their internal flash memory. They boot TEZI by default. TEZI presents itself with a user interface through which images can be selected and written to the internal flash. Once the internal flash has been written with a new image, the module will then boot that image and TEZI is no longer available.

TEZI shows its user interface on a connected display. Alternatively, `vncviewer` can be used. VNC is a network protocol and the TEZI VNC server can either be accessed over an Ethernet network or via USB network.

USB network is typically simpler as it just involves connecting the module to a host computer, Linux or Windows, using a USB cable. On the Verdin development board it is the USB-C connector X34 which connects to the NXP i.MX8's USB OTG port. Typically Linux and Windows systems have the necessary network-over-USB software installed. The module's IP address is set to `192.168.11.1` and the host computer will have the IP address `192.168.11.2`.

On Linux system start VNC viewer with:

   ```bash
   vncviewer 192.168.11.1
   ```

to show the TEZI screen:

![TEZI](artwork/tezi-0.png "TEZI")

The purpose of TEZI is to simplify installing of custom images on the internal flash. Since the flash is soldered onto the module it cannot be preprogrammed anymore using a flash programmers as it is common for high-volume production. Therefore Toradex preprograms the module's internal flash with TEZI.

## Installing Images with TEZI

TEZI can install from network servers or from USB drives. If the module is connected to a network with Internet access, TEZI will search the preconfigured Toradex servers for images and show them.

A USB drive can be plugged into any of the USB ports. TEZI will recognize it and search it for TEZI-compliant images. If it finds any it will add them to the list:

![TEZI Images](artwork/tezi-1.png "TEZI Images")

Network feeds can be enabled/disabled by clicking on the `Feeds (f)` button in the user interface.

A USB drive can contain any number of TEZI images. TEZI reads the meta data and displays them in its list.

To install an image simply select it from the list and click on the `Install (i)` button. Installing an image will erase all data that is on the internal flash. TEZI displays a warning message:

![TEZI Images](artwork/tezi-2.png "TEZI Images")

After confirming installation, a license page is shown:

![TEZI Images](artwork/tezi-3.png "TEZI Images")

After accepting the license the installation begins:

![TEZI Images](artwork/tezi-4.png "TEZI Images")

During the installation TEZI will display a slide show. Do not turn off the moodule. It will result in a corrupted system as the installation of the new image has not completed but TEZI has been erased already. Once the installation is complete TEZI presents a choice to power off the modulue, reboot it or return to TEZI itself.

![TEZI Images](artwork/tezi-5.png "TEZI Images")

Rebooting the module or powering it off and powering it on again will then boot the installed image.

## Preparing a USB Drive with TEZI Images

The build system automatically creates TEZI images. TEZI images are nothing more than *tar* archives that contain the actual image binaries and meta data.

Weighpoint TEZI images are named `core-image-weighpoint-<use>-<module>-<timestamp>-Tezi_1.0.tar`, where:

- `<use>` is either `prd` for production image or `dev` for development image
- `<module>` is either `verdin-imx8mm` for Verdin IMX8M Mini or `verdin-imx8mp` for Verdin IMX8M Plus
- `<timestamp>` is the date and time when the image was created

The *tar* archives have to extracted for TEZI to be able to use them. Linux and Windows system can extract the archives by double-clicking on them. As destination choose the USB inserted into your computer. Make sure that you keep the archives directory structure including the toplevel directory.

## Restoring TEZI

It is possible to restore TEZI on a module whose eMMC has been programmed with a different image. For that the USB software download mode of the NXP i.MX8M processor is used. It requires specific tools and following a procedure to enable the USB software download mode. Toradex has a detailed description on their website: [Loading Toradex Easy Installer](https://developer.toradex.com/easy-installer/toradex-easy-installer/loading-toradex-easy-installer/).

## Image Feeds

TEZI fetches images over the network from *image feeds*. Image feeds are sets of images that are provided for download by a web server. The default configuration of TEZI includes URLs to the Toradex image feeds. If the module is connected to a network and through that network has access to the Internet a list of images provided by the Toradex image feeds is shown.

It is possible to set up your own image feeds from a web server on a local network. Any web server can be used for this task. For these instructions we use the [NGINX](https://www.nginx.com/). NGINX (pronounced "engine x") is an open-source lightweight web server that is included with virtually all Linux distributions.

Configuration details for NGINX can be found on the web. The main configuration file is called `nginx.conf` and on Linux systems is typically located in `/etc/nginx`. Since TEZI uses *http* protocol for accessing image feeds the `http` section in the NGINX configuration file sets up the NGINX http server (it is actually *servers* as NGINX supports virtual hosting running multiple servers at the same time). Each server has its own `server {...}` section in the configuration file withing the `http {...}` section:

   ```bash
       server {
           listen       80;
           listen       [::]:80;
           server_name  _;
           root         /usr/share/nginx/html;
   
           # Load configuration files for the default server block.
           include /etc/nginx/default.d/*.conf;
   
           error_page 404 /404.html;
           location = /404.html {
           }
   
           error_page 500 502 503 504 /50x.html;
           location = /50x.html {
           }
       }
   ```

The above section shows the default settings after installing NGINX on a typical Linux system. The following variables are the most important:

- `server_name`: By default this variable is set to `_`. This allows the web server to run but it will only serve files to clients that are running on the same host as itself. Change this to the actual host name of the server.
- `root`: This field contains the path to the root directory from where the web server serves the files. In this directory the files for the TEZI image feeds are copied.

*Note:* Your network's DNS server needs to be able to resolve the host name to an IP address. You can check this by *pinging* the server from another system on the same network:

   ```bash
   $ ping threaddy.local
   PING threaddy.local (192.168.4.197): 56 data bytes
   64 bytes from 192.168.4.197: seq=0 ttl=64 time=1.381 ms
   64 bytes from 192.168.4.197: seq=1 ttl=64 time=1.379 ms
   64 bytes from 192.168.4.197: seq=2 ttl=64 time=1.410 ms
   64 bytes from 192.168.4.197: seq=3 ttl=64 time=1.705 ms
   ```

If you make changes to the configuration file you have to reload the NGINX server:

   ```bash
   sudo systemctl restart nginx
   ```

We are setting up the image feeds inside the directory `tezi` in the server root:

  ```bash
   sudo mkdir /usr/share/nginx/html/tezi
   ```

Inside this directory create file called `image_list.json`. You do not need to call it that name but can use another name; you just need to use the same name when setting up the feed in TEZI. The content of the file is:

   ```bash
   {
    "config_format": 1,
    "images": [
      "tswp-dev/image.json",
      "tswp-prd/image.json"
    ]
   }
   ```

For each image there provided by the feed there is an entry in the `images` list. The above example provides two images that are in the subdirectories `tswp-dev` for the development image and `tswp-prd` for the production image respectively. The entry points to the `image.json` file which contains the image meta data. TEZI downloads this file first and then accesses other data according to the content of the file.

Next you need to create the subdirectories for the two images:

   ```bash
   sudo mkdir /usr/share/nginx/html/tezi/tswp-dev
   sudo mkdir /usr/share/nginx/html/tezi/tswp-prd
   ```

Finally, you need to extract the TEZI images to the directories:

   ```bash
   sudo tar  xvf /path/to/image/core-image-weighpoint-dev-verdin-imx8mp-<timestamp>-Tezi_1.0.tar --strip-components=1 -C /usr/share/nginx/html/tezi/tswp-dev/
   sudo tar  xvf /path/to/image/core-image-weighpoint-prd-verdin-imx8mp-<timestamp>-Tezi_1.0.tar --strip-components=1 -C /usr/share/nginx/html/tezi/tswp-prd/
   ```

### **Manually Adding the Image Feed to TEZI**

Now you can use the TEZI user interface to add the image feed from your server to it. Click on `Feeds (f)` to open the feeds dialog and add your server:

![TEZI Add Feed](artwork/tezi-8.png "TEZI Add Feed")

Enter the feed's URL in the text field as `http://<servername>/tezi/image_list.json` replacing `<servername>` with the name of the server you entered into the NGINX configuration. Click on the add button (button with green + sign) to add the feed. The click on OK. TEZI will then contact the server to obtain the image list.

### **Using Zeroconf to Detect the Image Feed on a Local Network**

Entering the image feed server URL is cumbersome and error prone. Therefore TEZI also offers the possibility to detect image feed servers on a local network. For that purpose TEZI implements [Zero Configuration Networking (Zeroconf)](http://www.zeroconf.org/). Through Zeroconf a server advertises available services on the local network where clients can detect them.

The Linux Zeroconf service is called [Avahi](https://www.avahi.org/). Services are set up through configuration files in `/etc/avahi/services`. To announce the TEZI image feed service on the local network with Avahi create the file `tezi.server` in that directory with the following content:

   ```bash
   <?xml version="1.0" standalone='no'?>
   
   <!DOCTYPE service-group SYSTEM "avahi-service.dtd">
   <service-group>
     <name replace-wildcards="yes">Thayer Scale Installer Feed for Toradex Easy Installer</name>
     <service>
       <type>_tezi._tcp</type>
       <port>80</port>
       <txt-record>name=Thayer Scale Installer Feed for Toradex Easy Installer</txt-record>
       <txt-record>path=/tezi/image_list.json</txt-record>
       <txt-record>enabled=1</txt-record>
       <txt-record>https=0</txt-record>
     </service>
   </service-group>
   ```

*Note:* The `path` is relative to the `root` directory of the web server (see NGINX configuration above).

There is no need for restarting the Avahi service as it monitors the directory and picks up any addition of or changes to configuration files automatically. If there is a module running with TEZI on the local network it will immediately pick up the service announcement and display the services. The feed will also be added to TEZI's feed list:

![TEZI Zeroconf](artwork/tezi-7.png "TEZI Zeroconf")

*(zeroconf)* after the feed description indicates that the feed was detected on the local network through Zeroconf.

### **Automatic Image Installation**

An image can be tagged for automatic installation as soon as TEZI detects it. Used in conjunction with Zeroconf, that is particularly useful in a production environment.

To enable automatic installation for an image edit the `image.json` file for and change

   ```bash
   "autoinstall": false,
   ```

to

   ```bash
   "autoinstall": true,
   ```

# FreeRTOS Firmware Image for M Core

This section describes how to use the integrated FreeRTOS build system to create firmware images for the M core on the SoC.

## Building with the FreeRTOS Build Script

The script `tools/fbuild.sh` automatically builds FreeRTOS images using the integrated FreeRTOS build environment in `firmware`.

The build script provides an interactive menu for configuring the build. Follow the instructions to start building with the build script.

1. Change to the directory where you have cloned the repository into:

   ```bash
   cd ~/thayer/ts-weighpoint
   ```

2. Invoke the build script:

   ```bash
   tools/fbuild.sh
   ```

The script presents you with an interactive menu:

   ```bash
   BBUILDING FreeRTOS IMAGE
   =======================
   
   1) verdin-imx8mp
   2) verdin-imx8mm
   Please choose the machine to build for: 1
   
   1) weighpoint
   Please choose the image to build: 1
   
   1) production
   2) development
   Please choose the image type to build: 2
   
   Building FreeRTOS image from /develop/projects/thayer/ts-weighpoint/firmware/src/weighpoint...
   
   -- TOOLCHAIN_DIR: /develop/projects/thayer/ts-weighpoint/firmware/toolchains/arm-gnu-toolchain-12.2.rel1-x86_64-arm-none-eabi
   -- BUILD_TYPE: ddr_debug
   -- TOOLCHAIN_DIR: /develop/projects/thayer/ts-weighpoint/firmware/toolchains/arm-gnu-toolchain-12.2.rel1-x86_64-arm-none-eabi
   -- BUILD_TYPE: ddr_debug
   -- The ASM compiler identification is GNU
   -- Found assembler: /develop/projects/thayer/ts-weighpoint/firmware/toolchains/arm-gnu-toolchain-12.2.rel1-x86_64-arm-none-eabi/bin/arm-none-eabi-gcc
   -- The C compiler identification is GNU 12.2.1
   -- The CXX compiler identification is GNU 12.2.1
   
   [...]
   
   imxcm7.elf has a LOAD segment with RWX permissions
   Memory region         Used Size  Region Size  %age Used
       m_interrupts:         680 B         1 KB     66.41%
             m_text:       38228 B      2047 KB      1.82%
             m_data:       44216 B         2 MB      2.11%
            m_data2:          0 GB        12 MB      0.00%
   [100%] Built target weighpoint_rtos_imxcm7.elf
   
   SUCCESS: Bulding complete.
   ```

The FreeRTOS image is copied into the machine's deployment directory of the Yocto Project build environment: `build/deploy/images/<machine>`. When running a Yocto Project build the FreeRTOS image (if present) gets automatically integrated into the root file system of the Yocto Project image. Hence, if you created a new FreeRTOS image you will need to create a new Yocto Project image for the same target machine.

Since loading of the M core firmware image is carried out by the u-boot bootloader, the bootloader parttion on the eMMC of the Verdin module has to be updated. The easiest way of accomplishing that is through the TEZI installer. Please refer to section [Installing Images with TEZI](#installing-images-with-tezi) for details.

## Weighpoint FreeRTOS Firmware

The source code for the Weighpoint firmware is located in `firmware/src/weighpoint`. When selecting the *weighpoint* image the build script builds the source in that directory. Additional application sources can be added to the `firmware/src` directory and to the build sctipt accordingly.

The firmware prints output to the M core's console serial port. On the Toradex Verdin development board the M core console is accessible via `/dev/ttyUSB2`. To see the console output use a terminal program connected to `/dev/ttyUSB2`. For details on the serial consoles of the Verdin development board please refer to [Toradex Verdin Development Board](#toradex-verdin-development-board).

On boot the M core console shows these messages:

   ```bash
   INFO  [weighpoint_main.c](main:563) Thayer Scale Weighpoint FreeRTOS Application...
   INFO  [weighpoint_main.c](main:569) Started RPMsg Task
   INFO  [weighpoint_main.c](main:571) Started CAN Task
   INFO  [weighpoint_main.c](can_task:401) Initializing CAN interface: 1
   INFO  [weighpoint_main.c](can_task:477) CAN ready...
   INFO  [weighpoint_main.c](rpmsg_task:224) Nameservice sent, ready for incoming messages...
   ```

Once the Linux kernel loads the driver it will send the message *weighpoint* to the application running on the M core. The M core console shows:

   ```bash
   INFO  [weighpoint_main.c](rpmsg_task:245) Got message from <1024>: "|init|weighpoint" [len : 16]
   INFO  [weighpoint_main.c](rpmsg_task:249) Init: weighpoint
   ```

## Remote Processor Messaging

The firmware creates a communication channel from the M core to the Linux system running on the A53 cores via *Remote Processor Messaging (RPMsg)*. Once the application on the M core establishes the connection the Linux driver creates a tty device through which Linux applications can send messages to and recevice messages from the FreeRTOS applicaton on the M core. That device is `/dev/ttyRPMS30`.

The functionality can easily be tested from the Linux command line. On a terminal connected to the A53 core console:

   ```bash
   root@ts-weighpoint:~# tail -f /dev/ttyRPMSG30 &
   ```

You can now send messages to the M core:

   ```bash
   root@ts-weighpoint:~# echo -n "|echo|Test Message" > /dev/ttyRPMSG30
   root@ts-weighpoint:~# Test Message
   ```

The second line is the message echoed back by the FreeRTOS application on the M core.

On the M core console you will see this output whent the message is received:

  ```bash
   INFO  [weighpoint_main.c](rpmsg_task:245) Got message from <1024>: "|echo|Test Message" [len : 18]
   INFO  [weighpoint_main.c](rpmsg_task:333) Sent echo: "Test Message"
   ```

The M core application understands several different messages types. Please see section [Message Types](#message-types) for details.

*Note:* When sending messages directly to the RPMsg device with `echo` or from an application, all messages must be terminated with a newline character (`\n`).

*Note:* If the [MQTT-RPMsg Gateway](#mqtt-rpmsg-gateway) is running on the Weighpoint system, which is the default, connecting to `/dev/ttyRPMSG30` interferes with the gateway operation. For testing, you may either stop the gateway with

   ```bash
   root@ts-weighpoint:~# systemctl stop mqtt-rpmsg
   ```

or use the MQTT publish and subcribe tools to send messages via MQTT to the remote core which we do recommend.

## Message Types

The Weighpoint application for the M core accepts messages from different message types. The messages need to be formatted as `|<message type>|<message body>`. The content of `<message body>` depends on the message type. The following message types are defined.

- `init` - This message type is sent by the Linux driver on startup. It indicates to the M core application that the messaging channel has been established. The message body sent by the driver is `weighpoint`.
- `echo` - When this message type is received the application sends the string in the message body back to the Linux system. This is useful for testing. The message body can be any string.
- `cansend` - Sends a CAN frame to the CAN bus. The message body must be formatted as `<canid>#<data>`:
  - `canid` - 11-bit CAN bus identifier (3 characters in hexadecimal format)
  - `data` - data of up to 8 bytes in hexadecimal format
- `canrxmb` - Configures the CAN receive buffer. The message body must be formatted as `<filter>#<mask>`:
  - `filter` - 11-bit CAN bus identifier filter (3 characters in hexadecimal format)
  - `mask` - 11-bit mask for the filter bits (3 characters in hexadecimal format)

If an incorrectly formatted message is sent the application prints the following message to the M core console:

   ```bash
   INFO  [weighpoint_main.c](rpmsg_task:245) Got message from <1024>: "incorrect message" [len : 17]
   ERROR [weighpoint_main.c](rpmsg_task:336) Invalid message: "incorrect message"
   ```

## CAN Bus

The M core uses the CAN1 interface to send messages to and receive messages from a connected CAN bus. On the Verdin development board the CAN bus connectors are double row pin connectors:

![Verdin CAN Interface Connectors](artwork/verdin-can-pinout-1.png "Verdin CAN Interface Connectors")

The illustration shows the connectors and the pinout of the connectors. For the M core CAN interface connect `CAN1` (connector X59 on the Verdin development board) as follows:

- PIN2 - GND (grey dot)
- PIN3 - CAN-L (green dot)
- PIN4 - CAN-H (yellow dot)

The Verdin development board has 60 Ohms split termination (2 x 30 Ohms with center to GND) in place.

The CAN configuration used for the M core is:

- Bitrate: 1 MBit/s
- Frame Format: Standard Frame with 11-bit identifier and identifier extension bit (IDE) set to `0`.
- Data Field: 0 - 64 bits (0 - 8 bytes)

CAN identifiers are used to identify messages on the bus. They also determine the message priority. The smaller the message identifier the higher the priority. Message identifier *0h* is the highest priority. Message identifier *7ffh* is the lowest priority.

Since CAN is a broadcast-only bus, CAN controllers can filter messages based on their identifier to alleviate the software layer from processing messages it is not interested in. For that purpose, a *filter* and a *mask* are configured. The filter determines what bits of the identifier must be set or cleared. The mask determines which bits of the filter are applied. For example:

- filter: 122h = 001.0010.0011b
- mask: 7feh = 111.1111.1110b

means that message identifiers 122h and 123h will pass the filter as the mask's least significant bit is 0 and allows either a 0 or a 1 to pass. Messages pass the filter when:

   ```bash
   <received can id> & <mask> == <filter> & <mask>
   ```

For the above example:

rxid | filter | mask | rxid & mask | filter & mask | result
---: | -----: | ---: | ----------: | ------------: | ------
122h | 122h   | 7feh | 122h        | 122h          | pass
123h | 122h   | 7feh | 122h        | 122h          | pass
121h | 122h   | 7feh | 120h        | 122h          | block
124h | 122h   | 7feh | 124h        | 122h          | block

## CAN Bus Testing

To test CAN bus operation we recommend connecting the Verdin development board to an off-the-shelf USB CAN adapter. For our test we have been using the [Innomaker USB2CAN-Module](https://www.inno-maker.com/product/usb-can/):

![Innomaker USB2CAN](artwork/can-adapter.jpg "Innomaker USB2CAN")

However, other USB-to-CAN adapters will most likely work too.

On Linux systems USB-to-CAN adatpers are controlled by the *SocketCAN* kernel driver module. SocketCAN provides a socket interface to user space applications which builds upon the Linux network layer. While there are differences to TCP/IP and Ethernet networking, such as that CAN has no MAC-layer addressing and is a broadcast-only medium (no point-to-point connections), the APIs are mostly common. Therefore CAN interfaces can be listed and configured using the standard Linux tools for network adapters.

For example `ifconfig -a` is commonly used to list network interfaces and show their status. With a USB-to-CAN adapter attached to a Linux system:

  ```bash [!WARNING]
   $ ifconfig -a
   can0: flags=128<NOARP>  mtu 16
           unspec 00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-00  txqueuelen 10  (UNSPEC)
           RX packets 18  bytes 130 (130.0 B)
           RX errors 0  dropped 0  overruns 0  frame 0
           TX packets 74  bytes 518 (518.0 B)
           TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
   
   [other network devices follow]
   ```

The `flags` value shows the status. The interface `can0` in the example is currently disconnected. The `ip` commnad is used to configure and start the interface:

  ```bash
   sudo ip link set can0 type can bitrate 1000000
   sudo ip link set up can0
   ```

The first command sets the CAN bitrate to 1000000 (1 Mbit/s). The second command enables the CAN interface. The output of ifconfig:

   ```bash
   $ ifconfig can0
   can0: flags=193<UP,RUNNING,NOARP>  mtu 16
           unspec 00-00-00-00-00-00-00-00-00-00-00-00-00-00-00-00  txqueuelen 10  (UNSPEC)
           RX packets 18  bytes 130 (130.0 B)
           RX errors 0  dropped 0  overruns 0  frame 0
           TX packets 82  bytes 574 (574.0 B)
           TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0
   ```

now shows the interface as *UP* and *RUNNING*. The interface can now receive and send messages.

The Linux *can-utils* package, which is available for virtually any Linux distribution* provides utilities to interact with CAN interfaces, among them `cansend` and `candump`. Both tools have various options to control their behavior. Receiving CAN frames:

- `candump can0` - outputs all messages with any identifier (filter and mask are set to 0h) to the console
- `candump -c can0` - as above but prints the name of the interfaces in different colors (useful when monitoring multiple interfaces)
- `candump -c -c can0` - as above but prints the entire output of the interfaces in different colors (useful when monitoring multiple interfaces)
- `candump -t[a|d|z|A] can0` - add timestamp to output
  - `a` - absolute timestamp (system time)
  - `d` - delta timestamp (time between messages)
  - `z` - incremental timestamp starting from 0
  - `A` - absolute timestamp with date (system time)
- `candump can0<filter>:<mask>` - use <filter> and <mask> to filter message indentifiers
- `candump -h` - print options and instructions

Transmitting CAN frames:

- `cansend can0 <canid>#<data>` - send Classic CAN 2.0 data frame
  - `canid` - 11-bit CAN bus identifier (3 characters in hexadecimal format)
  - `data` - data of up to 8 bytes in hexadecimal format

## CAN Troubleshooting

CAN buses are pretty straight forward. If devices cannot exchange data over a CAN bus, the first things to check are:

- Wiring: Ensure that the devices are correctly wired with CAN-L and CAN-H are correctly connected and that GND is connected too. Ground connection is required by the CAN standard.
- CAN Standard: *Classic CAN 2.0* or *CAN FD (Flexible Data)*: While there are many commonalities between the two standards they are incompatible with each other. If one device operates using Classic CAN and the other CAN FD they are not able to exchange data.
- Bitrate: Both devices must use the same bitrate. That is also true for CAN FD albeit devices can switch data rates.
- Frame Format: While the identifier extension bit (IDE) dynamically switches between standar 11-bit message identifier and the extended 29-bit message identifier it is prudent to start with the basic 11-bit format on both sides.
- Filter/Mask: Make sure that the receivers are set to the correct filter/mask and that the tranmsitters are sending messages with the correct identifiers to pass the filters. If in doubt, start with filter and mask set to 0h.

CAN uses differntial signaling with a *recessive* state and a *dominant* state. In recessive state both, CAN-L and CAN-H, are at approximately biased 2.5V. During dominant state, the CAN-H signal is biased to approximately 3.5V and the CAN-L signal is biased to approximately 1.5V, resulting in an approximately 2V potential difference. CAN bus signals are relatively easy to trace with an oscilloscope:

![CAN Trace](artwork/can-trace.png "CAN Trace")

If you suspect that the CAN controllers are not outputting any signals connect a 2-channel oscilloscope:

- Connect oscilloscope channel 1 to the CAN-H and channel 2 to the CAN-L signal. Also connect GND for both probes.
- Set the probes attenuation factor to 1x (probes typically have a switch for that). Check the oscilloscope's scaling setting to match the probes' scaling.
- Set the oscilloscope's vertical scaling to 1V per division. Choose DC coupling. Adjust the vertical zero point to -2.5V.
- Set the oscilloscope's horizontal timing to 10us per division. This allows for a classical frame with 8 data bytes at 1 MBit/s bitrate to fit on the screen on most oscilloscopes.
- Set the trigger level to 3V and adjust the trigger position to the left side of the screen (we like to choose the first divider)
- Set the oscilloscope to free running trigger mode. Both signal lines should be in the center of the screen.
- Set the oscilloscope to single trigger.
- Send a CAN frame using `cansend`.

The signal trace of the frame should now appear on the oscilloscope's screen which indicates that sending is working correctly at least from the device the send was issued from. If the receiving end is not getting any data, check the configuration.

## FreeRTOS Application Development

For details on developing applications for the FreeRTOS operating system running on the Cortex M7 core refer to the document [README-FREERTOS](docs/README-FREERTOS.md).

# MQ Telemetry Transport (MQTT)

MQTT is a lightweight, publish-subscribe, machine-to-machine network protocol for message queue service. MQTT uses a broker to relay messages between clients. The Weighpoint system uses MQTT to send messages between local software components. The message broker on the Weighpoint system is [Eclipse Mosquitto](https://mosquitto.org/), an open-source MQTT message broker that implements MQTT protocol versions 5.0, 3.1.1, and 3.1.

Clients connect to the broker typically using TCP sockets. The send messages by publishing them to *topics* and receive messages by subsribing to topics. Topics are identified by their names.Topic names can be any UTF-8 string, although the use of special characters such as spaces, tabs, etc. is not recommended. It is common practice to use a hiearchy in topic with several elements. The elements are separated by a `/`.

## Weighpoint MQTT Topics

The Weighpoint topic hierachy starts with `tswp`. The currently defined topics are:

- `tswp/rproc/tx` - messages sent to this topic are forwarded by the [MQTT-RPMsg Gateway](#mqtt-rpmsg-gateway) to the FreeRTOS application running on the M core
- `tswp/rproc/rx` - messages received from the FreeRTOS application running on the M core are published to this topic by the [MQTT-RPMsg Gateway](#mqtt-rpmsg-gateway)

## Message Broker Security

The Mosquitto MQTT broker listens on these ports for incoming connections:

- `1883` - native MQTT protocol
- `9001` - MQTT over web sockets

While MQTT supports client authentication and authorization, it is currently not implemented. All clients are running locally on the Weighpoint system and the Mosquitto broker only accepts connections from local clients using the native MQTT protocol on port `1883`. The Mosquitto MQTT broker does not allow binding the web socket port to a particular network interface. Therefore, it accepts connections on port `9001` from any client on all network interfaces.

Message broker security will be added to a future release.

## MQTT-RPMsg Gateway

The MQTT-RPMsg Gateway relays messages received from MQTT to the FreeRTOS application on the M core via RPMsg and publishes messages received from the FreeRTOS application on the M core via RPMsg to MQTT. For details on RPMsg see [Remote Processor Messaging](#remote-processor-messaging).

The MQTT topics used for communication to and from the FreeRTOS application on the M core are:

- `tswp/rproc/tx` - messages sent to this topic are forwarded by the gateay to the FreeRTOS application running on the M core
- `tswp/rproc/rx` - messages received from the FreeRTOS application running on the M core are published to this topic by the gateway

Development images include the tools `mosquitto_pub` and `mosquitto_sub` to send messages to and receive messages from the FreeRTOS application. All messages are forwarded verbatim without any reformatting, processsing etc.

The current FreeRTOS application simply echos messages received on the `tx` channel back to the `rx` channel.

To test login through the system console and execute:

   ```bash
   root@ts-weighpoint:~# mosquitto_sub -h localhost -t tswp/rproc/rx &
   root@ts-weighpoint:~# mosquitto_pub -h localhost -t tswp/rproc/tx -m "|echo|hello wonderful world\n"
   hello wonderful world
   ```

The first command subscribes toe the `tswp/rproc/rx` topic to receive messages from the FreeRTOS application. The ampersand `&` sends the process into the background so that more commands can be issued from the command line. However, the output will still be sent to the console. The second command publishes a message to to the `tswp/rproc/tx` topic.

The command line parameters of the commands are:

- `-h` - host name or IP address, since the MQTT broker only listens to clients running on the same system this must be `localhost`, `127.0.0.1` (IPv4), or `::1` (IPv6)
- `-t` - MQTT topic
- `-m` - message (`mosquitto_pub` only)

*Note:* The `localhost` is the default for mosquitto_sub and mosquitto_pub and therefore the parameter `-h` can be omitted.

*Note:* Messages published to `tswp/rproc/tx` have to be formatted according to the messages types described in section [Message Types](#message-types).

*Note:* If you would like to separate sending and receiving you can use a SSH connection as a second commandline console and execute the subscribe command on one console and the publish command on another. Please refer to [Logging in via SSH](#logging-in-via-ssh) for details on how to log into the system using SSH.

### MQTT-RPMsg Gateway Message Definitions and Examples

The following sections explain the messages that can be sent via MQTT from Linux to the M core application. To follow the output on the M core console a serial terminal must be connected. See section [Weighpoint FreeRTOS Firmware](#weighpoint-freertos-firmware) for details.

To see CAN frames sent to the CAN bus, conenct a USB-to-CAN adapter to your Linux system and follow the instructions in [CAN Bus Testing](#can-bus-testing) to configure it. Use `candump <canif>` to output received messages.

#### Init Message

The *init* message is sent by RPMsg driver when it loads on system startup. The message does not invoke any actual function on the M core firmware other than being printed to the M core console. It can be extended to carry out functions according to the message payload.

On the Linux console enter:

   ```bash
   root@ts-weighpoint:~# mosquitto_pub -t tswp/rproc/tx -m "|init|hello world"
   ```

The message text after the `|init|` identifier can be any ASCII text. Special characters need to be escaped as it is common.

The output on the M core console is:

   ```bash
   INFO  [weighpoint_main.c](rpmsg_task:245) Got message from <1024>: "|init|hello world" [len : 17]
   INFO  [weighpoint_main.c](rpmsg_task:249) Init: hello world
   ```

#### Echo Message

The *echo* message causes the M core firmware to send the received message payload back to the Linux system.

On the Linux console enter:

   ```bash
   root@ts-weighpoint:~# mosquitto_sub -t tswp/rproc/rx &
   root@ts-weighpoint:~# mosquitto_pub -t tswp/rproc/tx -m "|echo|hello universe"
   ```

The first command starts listening on the MQTT topic `tswp/rproc/rx` to which the MQTT-RPMsg Gateway publishes messages it receives from the M core firmware. The second command sends the message.

The message text after the `|echo|` identifier can be any ASCII text. Special characters need to be escaped as it is common.

The output on the M core console is:

   ```bash
   INFO  [weighpoint_main.c](rpmsg_task:245) Got message from <1024>: "|echo|hello universe" [len : 20]
   INFO  [weighpoint_main.c](rpmsg_task:333) Sent echo: "hello universe"
   ```

#### CAN Send Message

The *cansend* message sends a CAN frame to the M core firmware which then outputs it to the CAN bus.

On the Linux console enter:

   ```bash
   root@ts-weighpoint:~# mosquitto_pub -t tswp/rproc/tx -m "|cansend|321#deadbeef"
   ```

The message text behind the `|cansend|` identifier must be in the format of `<canid>#<data>` with

- `canid` - 11-bit CAN bus identifier (3 characters in hexadecimal format)
- `data` - data of up to 8 bytes in hexadecimal format (up to 16 characters as each byte consists of two hexadecimal characters).

The output on the M core console is:

   ```bash
   INFO  [weighpoint_main.c](rpmsg_task:245) Got message from <1024>: "|cansend|321#deadbeef" [len : 21]
   INFO  [weighpoint_main.c](rpmsg_task:264) Sending remote message to CAN: id <321> length <4> "deadbeef"
   ```

A Linux system with a USB-to-CAN adapter with `candump` shows the received CAN frame:

   ```bash
   $ candump  can0
     can0  321   [4]  DE AD BE EF
   ```

The M core firmware accepts messages that are two long to fit into one CAN frame (more than 8 bytes) but truncates them:

   ```bash
   root@ts-weighpoint:~# mosquitto_pub -t tswp/rproc/tx -m "|cansend|321#112233445566778899AAAA"
   ```

The output on the M core console is:

   ```bash
   INFO  [weighpoint_main.c](rpmsg_task:245) Got message from <1024>: "|cansend|321#112233445566778899AAAA" [len : 35]
   INFO  [weighpoint_main.c](rpmsg_task:264) Sending remote message to CAN: id <321> length <11> "112233445566778899AAAA"
   ERROR [weighpoint_main.c](rpmsg_task:287) Message truncated: 11 > 8
   ```

The Linux system with the USB-to-CAN adapter receives:

   ```bash
   $ candump  can0
     can0  321   [8]  11 22 33 44 55 66 77 88
   ```

#### CAN Receive Message

CAN frames sent from a device on the CAN bus are received by the M core firmware and sent to the Linux system.

On the Linux console enter:

  ```bash
   mosquitto_sub -t tswp/rproc/rx
   ```

This command subscribes to messages received from the M core firmware.

On the Linux system with the USB-to-CAN adapter enter:

   ```bash
   cansend can0 123#11eeffdeadbeef
   ```

For how to use `cansend` refer to [CAN Bus Testing](#can-bus-testing). By default, the M core firmware only listens to CAN messages with the identifier *123h*.

The output on the M core console is:

   ```bash
   INFO  [weighpoint_main.c](can_task:512) Sending CAN message to remote <1024>: "122#11eeffdeadbeef" [len : 18]
   ```

The linux console now shows:

   ```bash
   root@ts-weighpoint:~# mosquitto_sub -t tswp/rproc/rx
   122#11eeffdeadbeef
   ```

#### CAN Receive Buffer Message

CAN filter and mask for receiving CAN frames can be set using the *canrxmb* message.

On the Linux console enter:

   ```bash
   root@ts-weighpoint:~# mosquitto_pub -t tswp/rproc/tx -m "|canrxmb|122#7fe"
   ```

The message text behind the `|canrxmb|` identifier must be in the format of `<cfilter>#<mask>` with

- `filter` - 11-bit CAN bus identifier filter (3 characters in hexadecimal format)
- `mask` - 11-bit mask for the filter bits (3 characters in hexadecimal format)

The output on the M core console is:

   ```bash
   INFO  [weighpoint_main.c](rpmsg_task:245) Got message from <1024>: "|canrxmb|122#7fe" [len : 16]
   INFO  [weighpoint_main.c](rpmsg_task:314) Setting CAN RX MB: filter <0x122>, mask <0x7fe>
   ```

For details on CAN bus identifiers and filtering, refer to [CAN Bus](#can-bus).

## MQTT Web Application

The Weighpoint system has the *LigHTTP* webserver installed. Through this server it can serve web pages to clients to provide a remote monitoring and user interface. To exchange data with the system the web applications can connect to the MQTT broker using the web socket interface. A demo application is included with the system.

### Usage

The application is a simple web form to demonstrate sending and receiving MQTT messages from within a web browser. The application can be accessed by either entering `http://ts-weighpoint` or `http://<ip-address>` with the IP address of the Weighpoint system into the address bar of a web browser running on another system connected to the same network:

![MQTT Web](artwork/tswp-web.png "MQTT Web")

The host name is pre-pooulated with `ts-weighpoint`. Using this host name will work on networks whose name server accepts a client's host name for name resolution. Otherwise the IP address can be used.

To use the web application, a connection to the MQTT broker has to be established first by either using the default settings for host name, port, and subscription topic or by entering values. The values for user name and password can be left empty. They are currently not in use as the Mosquitto MQTT server does not require authentication at this time. On a successful connection the message box shows:

  ```bash
   Connecting: host: ts-weighpoint, port: 9001, client id: tswp-client-52
   Subscribing to Topic: tswp/rproc/rx
   ```

The `client id` is arbitrarily generated by the web form. You can publish a message by entering it into the section *Publish Topic and Message*. For details refer to [MQTT-RPMsg Gateway Message Definitions and Examples](#mqtt-rpmsg-gateway-message-definitions-and-examples). Echo messages are routed to the M core application and echoed back:

   ```bash
   Topic Pub: tswp/rproc/tx, Message: |echo|Hello World
   Topic Sub: tswp/rproc/rx, Message : Hello World
   ```

The web application demonstrates how MQTT messages can be sent from the web form as well as asynchronously be received which is important for a monitoring web UI where the state of the monitored system can change without first submitting data from the form. For example, if a CAN message is received by the CAN controller and M core it is displayed in the message box without the need to refresh the web page.

### Development

The demo application can be used as a basis for development of a production application. Its source code is located in `ts-weighpoint/layers/meta-thayerscale-distro/recipes-application/tswp-web/files` and consists of these files:

- `tswp.html` - the HTML web page
- `style.css` - the CSS to format the web page
- `tswp.js` - Java script functions to support the web page
- `paho-mqtt.js` - [Eclipse Paho Java Script MQTT](https://www.eclipse.org/paho/index.php?page=clients/js/index.php) client library

The Java script functions in `tswp.js` implement the functionality to connect to and disconnect from the MQTT broker, to send messages and callback functions for status changes and receiving messages:

- `function startConnect()` - executed when the *Connect* button is pressed
- `function startDisconnect()` - executed when the *Disconnect* button is pressed
- `function publishMessage()` - executed when the *Publish* button is pressed
- `function onConnect()` - callback executed when the connection to the MQTT broker has been established
- `function onConnectionLost(responseObject)` - callback executed when the connection to the MQTT has been interrupted
- `function onMessageArrived(message)` - callback executed when a message from the MQTT broker has been received

The functions use functions and objects from the Eclipse Paho Java Script MQTT library. This library has to be present in the document root of the web server. It is currently installed with the demo web application in the same directory of the document root.

# Additional System Components

This section describes the integration of additional, non-standard open-source system components.

## OpENer

OpENer is an open-source Ethernet/IP stack for I/O adapter devices. It has orginally been developed by *Rockwell Automation, Inc.* and is licensed under an adapted BSD style license. OpENer supports multiple I/O and explicit connections and include the necessary objects and services to make EthernetIP-compliant products as defined in [The Etnernet/IP Specification](https://www.odva.org/wp-content/uploads/2020/05/PUB00213R0_EtherNetIP_Developers_Guide.pdf) published by [ODVA](http://www.odva.org/).

OpENer is built using the recipe in `ts-weighpoint/layers/meta-thayerscale-distro/recipes-connectivity/opener`. The recipe builds the OpENer source code from [OpENer's GitHub repository](https://github.com/EIPStackGroup/OpENer).

The default package `opener` includes the OpENer runtime libraries. The package `opener-sample` provides the sample application `OpENer`.

The OpENer sample application implements a sample adapter. It can be started with

   ```bash
   root@ts-weighpoint:~# OpENer eth0
   ```

which launches the application listening on interface `eth0` for incoming requests from an Ethernet/IP scanner. The sample application creates the following Ethernet/IP assemblies (CIP objects):

- Input Assembly - 100 (0x64)
- Output Assembly - 150 (0x96)
- Configuration Assembly - 151 (0x97)
- Heartbeat Input-only Assembly - 152 (0x98)
- Heartbeat Listen-only Assembly - 152 (0x99)
- Explicit Message Assebmly - 154 (0x9A)

The device and assemblies can be queried and accessed with an Ethernet/IP scanner. For testing purposes we used the [Hilscher Ethernet/IP Tool](https://kb.hilscher.com/pages/viewpage.action?pageId=97444743) which is free software but only available for Windows systems.

![Hilscher Ethernet/IP Tool](artwork/hilscher-eip-tool.png "Hilscher Ethernet/IP Tool")

To test connectivity to the OpENer adapter running on the Weighpoint system enter the IP address or hostname into the field *Target Node IPv4 address* and click on the button *Send ListIdentity Request (UDP boradcast)*. The tool will find the Weighpoint system and show it in the box *List of identified devices*. Clicking on the device list entry will show the device parameters in the box *Selected target device*.

## Profinet

Profinet is another industrial Ethernet solution. The Profinet stack built by the recipe in `ts-weighpoint/layers/meta-thayerscale-distro/recipes-connectivity/profinet` has been developed by *RT Labs*. The project is licensed under a modified GPLv3. The recipe builds the source code from [Profinet's GitHub repository](https://github.com/rtlabs-com/p-net).

The default package `profinet` includes the runtime libraries. The package `profinet-sample` provides the sample application `pn_dev`. The sample application implements a simple sample device with simulated LEDs. The sample application calls the script `set_profinet_leds` to simulate the LED status changes. There is also a script `set_network_parameters` which attempts to set the network parameters of the host system. This script is developed for Ubuntu systems and will not work with the Weighpoint system. There is, however, no need to change the network parameters of the system. The script is only included for completeness.

The Profinet sample application can be started with

   ```bash
   root@ts-weighpoint:~# pn_dev
   ```

To test connectivity to the Profinet device we used [Profinet Commander](https://profinetcommander.com/) which is free software. Starting the software shows its main window:

![Profinet Commander Main Window](artwork/profinet-commander-1.png "Profinet Commander Main Window")

To discover Profinet devices on the network click the *Browse* button and in the browse window click on the *DCP Indentify All* button. The *PROFINET Device List* box should then show the identified device.

![Profinet Commander Browse Window](artwork/profinet-commander-2.png "Profinet Commander Browse Window")

Selecting the device and clicking on the *Start LED Flash* button executes the `set_profinet_leds` script. The script simply creates files for the two simulated LEDs in the directory from where `pn_dev` was started.

## Software Updater

The system is equipped with a simple software updater service that can install software packages (from RPM archives). The updater service works in conjunction with the media automount service. The updater service does not automatically install packages but communicates with the UI (or another application) via 2 MQTT channels:

- `tswp/update/ui/tx`: channel on which the updater service sends messages to the UI
- `tswp/update/ui/rx`: channel on which the updater service receives messages from the UI

The update workflow is:

1. Media automount service detects a media (typically USB drive) plugged into the system.
2. Media automount service sends media mount point to the updater service.
3. Updater service notifies UI of the mounted media by sending `mount:<mount point>` to the UI on the MQTT channel `tswp/update/ui/tx`. `<mount point>` is the directory to which the media has been mounted: `mount:/media/sda1`. Typically, the UI can ignore this message unless it wants to keep track of the mounted media.
4. Updater service scans the media for installable RPM packages. It only scans the toplevel (root) directory of the media and does not descent into any subdirectories. The updater services determines an installable package by its RPM header and if the package's architecture.
5. Updater service sends a list of all installable RPM packages to the UI on the MQTT channel `tswp/update/ui/tx`: `rpmlist:<package1>;<package2>;`. The list entries `<packagex>` contain the full path to the package: `rpmlist:/media/sda1/nano-6.2-r0.cortexa53.rpm;/media/sda1/vim-9.0.1211-r0.cortexa53.rpm;`. The semicolon (`;`) serves as the list delimiter and the list is also terminated with it.
6. To install a package, he UI repsonds to the updater service by sending `install:<package>` on the `tswp/update/ui/rx` channel. `<package>` is the full path and name of the package: `install:/media/sda1/vim-9.0.1211-r0.cortexa53.rpm`. (*Note:* there is no semicolon at the end.)
7. The updater service attempts to install the package.
   1. On successful installation the updater service sends the message `install:OK`.
   2. If there is an error the updater service sends a message `install:error: <error message>`. `<error message>` is a detailed message from RPM why the installtion failed.
8. When the USB drive is removed the updater services sends `umount:<mount point>` to the UI via the `tswp/update/ui/tx` channel.

The updater can only install packages whose dependencies are met. The dependencies are checked by RPM. If one or more dependencies are not met then the eoor message contains a list with the missing dependencies:

   ```bash
   install:error: Failed dependencies:
    desktop-file-utils is needed by vim-9.0.1211-r0.cortexa53
   ```

In this case all missing dependencies must be installed first before the actual package can be installed.

The following transcript shows a simulated installation using `mosquitto_pub` and `mosqitto_sub` instead of a UI using a USB drive that contains the two packages `nano-6.2-r0.cortexa53.rpm` and `vim-9.0.1211-r0.cortexa53.rpm`. The `vim` package has a dependency that is not met by system. Sending commands with `mosquitto_pub` in interleaved with the output from `mosquitto_sub`.

   ```bash
   root@ts-weighpoint:~# mosquitto_sub -t tswp/update/ui/tx &
   
   [USB drive inserted]
   mount:/media/sda1
   rpmlist:/media/sda1/nano-6.2-r0.cortexa53.rpm;/media/sda1/vim-9.0.1211-r0.cortexa53.rpm;
   
   root@ts-weighpoint:~# mosquitto_pub -t tswp/update/ui/rx -m "install:/media/sda1/vim-9.0.1211-r0.cortexa53.rpm" 
   install:error: Failed dependencies:
    desktop-file-utils is needed by vim-9.0.1211-r0.cortexa53
   
   mosquitto_pub -t tswp/update/ui/rx -m "install:/media/sda1/nano-6.2-r0.cortexa53.rpm" 
   install:OK
   
   [USB drive removed]
   umount:/media/sda1
   ```
