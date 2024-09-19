![ibeeto](../artwork/ibeeto-logo.png "ibeeto")

# Thayer Scale Weighpoint Custom Carrier Board

This document outlines the hardware integration of the custom carrier board for Verdin modules. The document only provides information about hardware configuration that is specific to the carrier board. Any hardware devices that are part of the Verdin module are described in the common [README](../README.md).

## Table of Contents

- [History](#history)
- [Recovery Mode](#recovery-mode)
- [Hardware Configuration](#hardware-configuration)
  - [Temperature Sensor](#temperature-sensor)
  - [GPIO](#general-purpose-io-gpio)
  - [Ferrite Random Access Memory (FRAM)](#ferrite-random-access-memory-fram)
  - [CAN Bus](#can-bus)
  - [USB Ports](#usb-ports)
  - [JTag](#jtag)
  - [UART](#uart)
  - [Ethernet](#ethernet)
  - [Displays](#displays)

## History

Version     | Date       | Author             | Description
----------- | ---------- | ------------------ | -------------------------------------------
1.0         | 2022/10/26 | Rudolf J Streif    | Initial Version

## Recovery Mode

If the eMMC has been preprogrammed and you need to replace the image with a new one or if the system does not boot anymore for any reason you can use the *Recovery Mode* to load the *Toradex Easy Installer* and flash a new image.

To enable recovery mode, perform the following steps:

- Turn off the carrier board and install a jumper on connector J17.
- Connect a USB cable to connector J14 and to your computer.
- Turn the carrier board back on.
- Change directory to `ts-weighpoint/tools/recovery`.
- Run the recovery tool: `sudo ./recovery-linux.sh`.

The tools starts searching for a device and downloads TEZI. After the download is complete, the carrier board is restarted and the TEZI GUI appears on a connected display. From there follow the [Toradex Easy Installer (TEZI)](../README.md#toradex-easy-installer-tezi) instructions from the main README.

## Hardware Configuration

### Temperature Sensor

A Texas Instruments TMP75 temperature sensor is connected to I2C bus 3 on address 0x4F. The sensor is autmatically detected by the operating system. It can be queried from the command line:

```bash
root@ts-weighpoint:~# sensors
tmp75c-i2c-3-4f
Adapter: 30a50000.i2c
temp1:        +40.4 C  (high = +80.0 C, hyst = +75.0 C)
```

The `sensors` tool is part of the `lm-sensors` (Linux Monitoring Sensors) package. The [lm-sensors source code](https://github.com/lm-sensors/lm-sensors) is published on Github. The Linux manual page [libsensors(3)](https://linux.die.net/man/3/libsensors) describes the public APIs for use in user-space applications. The sensors library can be configures through the file `/etc/sensors3.conf` on the target system.

### General Purpose I/O (GPIO)

Six GPIOs are used to control six LEDs, three green and three red. The LEDs are in a block to the right on the component side of the carrier board.

GPIO Chip | GPIO Offset | LED Designator | LED Color | LED Position
--------- | ----------- | -------------- | --------- | ------------
0         | 0           | D17            | green     | right, bottom
0         | 1           | D19            | green     | right, middle
0         | 5           | D21            | green     | right, top
0         | 6           | D18            | red       | left, bottom
0         | 7           | D20            | red       | left, middle
0         | 8           | D22            | red       | left, top

From the command line the LEDs can be controlled using `gpioset <gpiochip> <gpiooffset>=<value>`, where

- `gpiochip` - the index of the GPIO chip (always 0 for the LEDs)
- `gpiooffset` - the offset of the GPIO (refer to the table above)
- `value`:
  - `0` - turn LED off
  - `1` - turn LED on

The tool `gpioset` is part of the Linux `libgpiod` library. The [libgpiod source code](https://git.kernel.org/pub/scm/libs/libgpiod/libgpiod.git/) is hosted by the Linux kernel Git server. [Public libgpiod API documentation](https://libgpiod.readthedocs.io/en/latest/index.html) is hosted by *ReadTheDocs*.

### Ferrite Random Access Memory (FRAM)

The 64kB Infineon/Cypress FM25CL64B FRAM device on the carrier board can be accessed through the Linux *sysfs* interface.

To erase the device:

```bash
root@ts-weighpoint:~# dd if=/dev/zero of=/sys/class/spi_master/spi1/spi1.0/eeprom bs=1k count=64
64+0 records in
64+0 records out
65536 bytes (66 kB, 64 KiB) copied, 1.9267 s, 34.0 kB/s
```

To write data from the beginning of the device:

```bash
0+1 records in
0+1 records out
13 bytes copied, 0.000785124 s, 16.6 kB/s
```

To read data from a location of the device:

```bash
root@ts-weighpoint:~# dd if=/sys/class/spi_master/spi1/spi1.0/eeprom bs=1 skip=6 count=5 status=none
World
```

From your own applications use `open`, `read`, `write`, `lseek`, and `close` to work with the FRAM device. A simple sample program:

```bash
#include <unistd.h>
#include <fcntl.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <string.h>
#include <stdio.h>

int main()
{
   int n, f;
   char buff[100];
   char *message = "Hello world written to FRAM";

   f = open("/sys/class/spi_master/spi1/spi1.0/eeprom",O_RDWR);

   printf("writing to FRAM\n");
   write(f, message, strlen(message));

   memset(buff, '\0', sizeof(buff));
   lseek(f, 0, 0);
   read(f, buff, 100);

   printf("reading from FRAM: <%s>\n", buff);

   printf("seeking within FRAM\n");

   lseek(f, 6, 0);

   memset(buff, '\0', sizeof(buff));
   read(f, buff, 5);

   printf("seeked from FRAM: <%s>\n", buff);

   close(f);
}
```

You can compile the program on the target using:

```bash
root@ts-weighpoint:~# gcc fram_test.c -o fram_test
```

And run it:

```bash
root@ts-weighpoint:~# ./fram_test 
writing to FRAM
reading from FRAM: <Hello world written to FRAM
>
seeking within FRAM
seeked from FRAM: <world>
```

### CAN Bus

The CAN bus works exactly the same on the carrier board as it does on a Toradex Verdin development. For details refer to [CAN Bus](../README.md#can-bus) instructions from the main README.

CAN bus signals are accessible on the carrier board:

Connector | Pin(s) | Signal
--------- | ------ | ------
J8        | 3, 4   | GND
J8        | 5, 6   | FGND
J8        | 7, 8   | CANH (5V)
J8        | 9, 10  | CANL (5V)
J9        | 4, 10  | GND
J9        | 5, 11  | FND
J9        | 1, 7   | CANH (5V)
J9        | 3, 9   | CANL (5V)

The CAN bus interface is field-isolated.

### USB Ports

Four USB ports are provided on the carrier board:

Connector | Connector Type   | Function
--------- | ---------------- | --------
J14       | USB Micro AB 2.0 | SoC USB1 OTG host/device
J15       | USB Type-A 2.0   | SoC USB2 via USB2514BI Hub
J16       | USB Type-A 2.0   | SoC USB2 via USB2514BI Hub
J1        | Molex 1.25MM 5P  | SoC USB2 via USB2514BI Hub

### JTag

JTag connector for debugging of Cortex-M7 core via connector J6.

### UART

The two UART ports provide the console interfaces for the Cortex-A53 cores (UART3 / J3) and the Cortex-M7 core (UART4 / J7).

Both UART connectors are JST PA series 3 pin connectors with 2mm pitch. The pinouts are identical for both:

J3/J7 Pin | Signal
--------- | ------
1         | GND
2         | RX
3         | TX

Signal voltage for both is 3.3V.

*Note:* On Verdin modules equipped with WiFi/Bluetooth module UART4 is used for Bluetooth and the Cortex-M7 console is not available anymore after the Linux OS boots. However, the Cortex-M7 firmware continues to operate normally.

### Ethernet

10/100/1000-Base is provided on connector J10 (JXD0-0025NL J45 connector with magnetics). The signals are driven by the SoC Ethernet port 1 with built-in BaseT PHY.

### Displays

Displays can be connected via HDMI (J13) and/or LVDS (J12 on the bottom side of the board). J12 includes an I2C interface for a touch screen.

