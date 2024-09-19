![ibeeto](../artwork/ibeeto-logo.png "ibeeto")

# Thayer Scale WeighPoint Zephyr Build System

Zephyr is a small-footprint real-time operating system (RTOS) designed for resource-constraint devices. In this environment Zephyr is built for the Cortex-M core of the Toradex Verdin IMX8MM (Cortex-M4) and Verdin IMX8MP (Cortex-M7).

The [Zephyr Project](https://www.zephyrproject.org) website provides details on the project. Up-to-date documentation can be found at [latest Zephyr Project documentation](https://docs.zephyrproject.org/latest).

## Table of Contents

- [Thayer Scale WeighPoint Zephyr Build System](#thayer-scale-weighpoint-zephyr-build-system)
  - [Table of Contents](#table-of-contents)
  - [History](#history)
  - [Workstation Setup](#workstation-setup)
    - [Debian and Ubuntu](#debian-and-ubuntu)
    - [Fedora](#fedora)
  - [Zephyr Build Environment](#zephyr-build-environment)
  - [Building](#building)
    - [Building with the Build Script](#building-with-the-build-script)
    - [Manually Building](#manually-building)
    - [Cortex-M Memory](#cortex-m-memory)
      - [i.MX8M Mini Cortex-M4 Memory](#imx8m-mini-cortex-m4-memory)
      - [i.MX8M Plus Cortex-M7 Memory](#imx8m-plus-cortex-m7-memory)
      - [Supported Configurations](#supported-configurations)
  - [Executing the Zephyr Image](#executing-the-zephyr-image)
    - [Bootstrapping with the Bootloader](#bootstrapping-with-the-bootloader)
    - [Bootstrapping with Linux](#bootstrapping-with-linux)
    - [Cortex-M Console](#cortex-m-console)

## History

Version     | Date       | Author             | Description
----------- | ---------- | ------------------ | -------------------------------------------
1.0         | 2022/10/26 | Rudolf J Streif    | Initial Version

## Workstation Setup

The Zephyr build system requires certain software packages to be installed on your workstation. The list and name of the packages depends on the Linux distribution you are using on your workstation.

The main dependencies and their minimum required versions are:

Tool          | Minimum Version
------------- | ---------------
[CMake](https://cmake.org/) | 3.20.0
[Python](https://www.python.org/) | 3.8
[Devicetree Compiler](https://www.devicetree.org/) | 1.7.0

### Debian and Ubuntu

For Debian and Ubuntu run the following command to install the software packages required for building:

```bash
$ sudo apt update
$ sudo apt upgrade
$ sudo apt install --no-install-recommends git cmake ninja-build gperf \
  ccache dfu-util device-tree-compiler wget python3-dev python3-pip \ python3-setuptools python3-tk python3-wheel xz-utils file \
  make gcc gcc-multilib g++-multilib libsdl2-dev libmagic1
```

I

### Fedora

For Fedora run the following command to install the software packages required for building:

```bash
$ sudo dnf update
$ sudo dnf group install "Development Tools" "C Development Tools and Libraries"
$ sudo dnf install git cmake ninja-build gperf ccache dfu-util dtc wget \
  python3-pip python3-tkinter xz file glibc-devel.i686 libstdc++-devel.i686 \ python38 SDL2-devel
```

Use the following commands to verify the versions of the main tools:

```bash
cmake --version
python3 --version
dtc --version
```

## Zephyr Build Environment

The Zephyr build environment is integrated with the Yocto Project build environment. Refer to the document [README](../README.md) for instructions on how to set up the Yocto Project build environment.

The Zephyr build environment is integrated into the Yocto Project build environment in the directory `zephyr`. If you installed the Yocto Project build environment into your home directory then you can find the Zephyr build environment in `~/thayer/verdin/zephyr`. The directory contains the following subdirectories for the various Zephyr components:

- `bootloader` - MCUBoot bootloader code for various microcontrollers
- `modules` - Auxillary Zephyr modules and libraries
- `tools` - Build and integration tools
- `zephyr` - Zephyr core modules

Zephyr builds are handled by its own meta-tool called `west`. It is included with the build environment. All build output is placed in the directory `zephyr/build/` inside the Zephyr build environment e.g. `~/thayer/verdin/zephyr/zephyr/build`. A successful build creates a Zephyr image named `zephyr.bin`. This image contains the Zephyr RTOS kernel, the application program and any libraries required to run the application program. The image is created in the directory `zephyr/build/zephyr`.

## Building

To build a Zephyr image with the integrated build environemtn either the build script `zbuild.sh` can be used or the build can be carried out be executing the individual build commands.

### Building with the Build Script

The build script `zbuild.sh` is located in the `tools` directory together with the build and integration tools for the Yocto Project d.g. `~/thayer/verdin/tools`.

The build script provides an interactive menu for configuring the build. Follow the instructions to start building with the build script.

1. Change to the directory where you have cloned the repository into:

   ```bash
   cd ~/thayer/verdin
   ```

2. Invoke the build script:

   ```bash
   tools/zbuild.sh
   ```

   The script presents you with an interactive menu:

   ```bash
   BUILDING ZEPHYR IMAGE
   =====================
   
   1) verdin-imx8mm
   2) verdin-imx8mp
   Please choose the machine to build for: 1
   
   1) philosophers
   Please choose the image to build: 1
   
   Building Zephyr image...
   
   -- west build: making build dir /develop/projects/thayer/verdin/zephyr/zephyr/build pristine
   -- west build: generating a build system
   
   [...]
   
   [150/150] Linking C executable zephyr/zephyr.elf
   Memory region         Used Size  Region Size  %age Used
                DDR:          0 GB        12 MB      0.00%
              FLASH:       28090 B         2 MB      1.34%
                RAM:       17368 B         2 MB      0.83%
           IDT_LIST:          0 GB         2 KB      0.00%
   
   SUCCESS: Bulding complete.
   ```

*Note*: The machine `verdin-imx8mp` can execute the Zephyr image from different types of memory. For that machine the build script presents a choice of memory. Please refer to section [Cortex-M Memory](#cortex-m-memory) for details.

The Zephyr image is copied into the machine's deployment directory of the Yocto Project build environment: `build/deploy/images/<machine>`. When running a Yocto Project build the Zephyr image (if present) gets automatically integrated into the root file system of the Yocto Project image. Hence, if you created a new Zephyr image you will need to create a new Yocto Project image for the same target machine.

### Manually Building

Manually building requires initialization of the Zephyr build environment and then running `west` to build the image.

1. Change to the directory of the Zephyr build environment:

   ```bash
   cd ~/thayer/verdin/zephyr
   ```

2. Invoke the build script:

   ```bash
   $ source .venv/bin/activate
   (.venv) $
   iii```

   The prompt prefix `(.venv)` indicates that all commands are now executed within the Python virtual execution environment. Once the Python virtual environment is no longer needed, it can be exited by typing `deactivate`.

3. Execute the build:

   To execute a build you need to determine for what machine you would like to build the Zephyr image:

   Verdin SoM  | Execution Memory | Zephyr Machine
   :---------- | :--------------- | :-----------
   IMX8MM      | TCML             | mimx8mm_evk
   IMX8MP      | DDR              | mimx8mp_evk_ddr
   IMX8MP      | ITCM             | mimx8mp_evk_itcm

   *Note*: The Verdin SoM `IMX8MP` can execute the Zephyr image from different types of memory. For that machine the build script presents a choice of memory. Please refer to section [Cortex-M Memory](#cortex-m-memory) for details.

   You also need to specify source directory containing the Zephyr application source code and manifest.

   The Zephyr examples are located inside the `samples` directory. The simplest example is `hello_world` which prints a message to the console.

   To build `hello_world` for the Verdin IMX8MP SoM execute:

   ```bash
   (.venv) $ cd zephyr
   (.venv) $ build -p always -b mimx8mp_evk_ddr samples/hello_world
   -- west build: making build dir /develop/projects/thayer/verdin/zephyr/zephyr/build pristine
   -- west build: generating a build system
   Loading Zephyr default modules (Zephyr base).
   -- Application: /develop/projects/thayer/verdin/zephyr/zephyr/samples/hello_world
   -- Found Python3: /develop/projects/thayer/verdin/zephyr/.venv/bin/python3.10 (found suitable exact version "3.10.7") found components: Interpreter 
   
   [...]
   
   [149/149] Linking C executable zephyr/zephyr.elf
   Memory region         Used Size  Region Size  %age Used
                DDR:          0 GB        12 MB      0.00%
              FLASH:       15046 B         2 MB      0.72%
                RAM:        3776 B         2 MB      0.18%
           IDT_LIST:          0 GB         2 KB      0.00%
   
   ```

   The option `-p always` instructs `west` to always start with a pristine build area.

   The executable is located in `build/zephyr/zephyr.bin`:

   ```bash
   (.venv) $ ls build/zephyr/zephyr.bin
   build/zephyr/zephyr.bin
   ```

### Cortex-M Memory

The Cortex-M cores on the i.MX8M SoC (Cortex-M4 on i.MX8M Mine and Cortex-M7 on i.MX8M Plus) have access to different RAM areas from which they can execute code and load data. The memory can be connected to one or both of the two memory buses *System Bus* and *Code Bus*. The System Bus is for loading data while the Code Bus is for fetching code.

The memory regions are not only accessible by the Cortex-M core but also be the Cortex-A53 cores. That allows for the Cortex-A53 cores to bootstrap the Cortex-M core. Please reefer to section [Executing the Zephyr Image](#executing-the-zephyr-image) on how to bootstrap the Cortex-M core.

#### i.MX8M Mini Cortex-M4 Memory

Memory regions on the M4 are mapped as follows:

Region  | Cortex-A53            | Cortex-M4 System Bus  | Cortex-M4 Code Bus    | Size  | Zephyr Support
:------ | :-------------------- | :-------------------- | :-------------------- | ----: | :--------------
OCRAM   | 0x00900000-0x0093FFFF | 0x20200000-0x2023FFFF | 0x00900000-0x0093FFFF | 256kB | code, data
TCMU    | 0x00800000-0x0081FFFF | 0x20000000-0x2001FFFF |                       | 128kB | data
TCML    | 0x007E0000-0x007FFFFF |                       | 0x1FFE0000-0x1FFFFFFF | 128kB | code
OCRAM_S | 0x00180000-0x00187FFF | 0x20180000-0x20187FFF | 0x00180000-0x00187FFF |  32kB | code, data

The memory regions are:

- OCRAM: On-Chip RAM (static RAM region)
- TCMU: Tightly Coupled Memory Upper (memory with close coupling to core for faster access)
- TCML: Tightly Coupled Memory Lower (memory with close coupling to core for faster access)
- OCRAM_S: On-Chip RAM for state preservation

#### i.MX8M Plus Cortex-M7 Memory

Memory regions on the M7 are mapped as follows:

Region  | Cortex-A53            | Cortex-M7 System Bus  | Cortex-M7 Code Bus    | Size  | Zephyr Support
:------ | :-------------------- | :-------------------- | :-------------------- | ----: | :--------------
OCRAM   | 0x00900000-0x0098FFFF | 0x20200000-0x2028FFFF | 0x00900000-0x0098FFFF | 576kB | code, data
DTCM    | 0x00800000-0x0081FFFF | 0x20000000-0x2001FFFF |                       | 128kB | data
ITCM    | 0x007E0000-0x007FFFFF |                       | 0x00000000-0x0001FFFF | 128kB | code
OCRAM_S | 0x00180000-0x00188FFF | 0x20180000-0x20188FFF | 0x00180000-0x00188FFF |  36kB | code, data
DDR     | 0x80000000-0x803FFFFF | 0x80200000-0x803FFFFF | 0x80000000-0x801FFFFF |   2MB | code, data

The memory regions are:

- OCRAM: On-Chip RAM (static RAM region)
- DTCM: Data Tightly Coupled Memory (memory with close coupling to core for faster access)
- ITCM: Instruction Tightly Coupled Memory (memory with close coupling to core for faster access)
- OCRAM_S: On-Chip RAM for state preservation
- DDR: System DRAM

#### Supported Configurations

The following memory configurations are currently supported by the Zephyr build system:

Verdin SoM  | Cortex-M Core | Execution Memory | Data Memory | Zephyr Machine
:---------- | :------------ | :--------------- | :-----------| :-----------
IMX8MM      | M4            | TCML             | TCMU        | mimx8mm_evk
IMX8MP      | M7            | DDR              | DDR         | mimx8mp_evk_ddr
IMX8MP      | M7            | ITCM             | DTCM        | mimx8mp_evk_itcm

Selecting the Zephyr machine selects execution memory and data memory at the same time.

## Executing the Zephyr Image

The Cortex-M does not have its own QSPI flash memory and therefore needs to be started by the Cortex-A53. The Cortex-A53 is responsible for bootstrapping the Cortex-M:

1. Load the Zephyr image to the correct memory region
2. Put Cortex-M in reset
3. Set Cortex-M program counter and stack pointer
4. Take Cortex-M out of reset

The Cortex-A53 can perform these steps at the bootloader level or after the Linux system has booted.

### Bootstrapping with the Bootloader

Bootstrapping the Cortex-M with the u-boot bootlader is the preferred method for testing as it does not require the entire Linux system to boot first:

1. Create a Linux system image and copy it an SD card as explained in [README](../README.md).

2. Copy the Zephyr image to the `boot` partition of the SD card:

   `cp zephyr.bin /run/media/<user>/boot`

3. Insert the SD card into the Verdin development board and start the board. The bootloader u-boot starts running.

4. On the countdown prompt `Hit any key to stop automount: 1` interrupt the boot process.

5. Bootstrapping depends on the memory configuration of the Zephyr image:

   a) DDR/DDR

      ```bash
      fatload mmc 1:1 <address> zephyr.bin
      dcache flush
      bootaux <address>
      ```

    b) TCML/TCMU and ITCM/DTCM

      ```bash
      fatload mmc 1:1 0x48000000 zephyr.bin
      cp.b 0x48000000 <address> 20000
      bootaux <address>
      ```

Please refer to the table for the correct value of `<address>`:

Verdin SoM  | Cortex-M Core | Configuration | `<address>`
:---------- | :------------ | :------------ | :----------
IMX8MM      | M4            | TCML/TCMU     | 0x7e0000
IMX8MP      | M7            | DDR/DDR       | 0x80000000
IMX8MP      | M7            | ITCM/DTCM     | 0x7e0000

### Bootstrapping with Linux

[TBD]

### Cortex-M Console

Please refer to [README](README.md#Logging_in_via_Serial_Console) on how to attach a serial console to monitor the Cortex-M console output.

