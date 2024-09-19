![ibeeto](../artwork/ibeeto-logo.png "ibeeto")

# Toradex Verdin System-on-Module

Instructions for the Toradex Verdin System-on-Module (SoM) and the Verdin Development Board.

## Table of Contents

- [Toradex Verdin System-on-Module](#toradex-verdin-system-on-module)
  - [Table of Contents](#table-of-contents)
  - [History](#history)
  - [Verdin System-on-Module (SoM)](#verdin-system-on-module-som)
  - [Verdin Development Board](#verdin-development-board)
    - [Board Layout](#board-layout)
      - [Development Board Connectors](#development-board-connectors)
        - [Verdin Module Connector (X1)](#verdin-module-connector-x1)
        - [Power Connectors (X57, X58)](#power-connectors-x57-x58)
        - [Debug Connector (X66)](#debug-connector-x66)
        - [Video Output Connectors (X37, X48)](#video-output-connectors-x37-x48)
        - [Ethernet Connectors (X25, X35)](#ethernet-connectors-x25-x35)
        - [USB-C DRP/DRD Connector (X34)](#usb-c-drpdrd-connector-x34)
        - [USB-A Host Connectors (X53)](#usb-a-host-connectors-x53)
        - [SD Card Connector (X55)](#sd-card-connector-x55)
        - [Module-specific Mezzanine Board Connector (X52)](#module-specific-mezzanine-board-connector-x52)
      - [Development Board Buttons](#development-board-buttons)
        - [Power On/Off (SW2)](#power-onoff-sw2)
        - [Reset (SW1)](#reset-sw1)
        - [Recovery (SW3)](#recovery-sw3)

## History

Version     | Date       | Author             | Description
----------- | ---------- | ------------------ | -------------------------------------------
1.0         | 2022/10/17 | Rudolf J Streif    | Initial Version

## Verdin System-on-Module (SoM)

Toradex designed and manufactures Verdin SoM in two main variants:

- [Verdin iMX8M Mini](https://www.toradex.com/computer-on-modules/verdin-arm-family/nxp-imx-8m-mini-nano) (Verdin Mini)
- [Verdin iMX8M Plus](https://www.toradex.com/computer-on-modules/verdin-arm-family/nxp-imx-8m-plus) (Verdin Plus)

The Verdin Mini is based on the NXP i.MX 8M Mini SoC. This SoC features four ARM Cortex-A53 cores, one ARM Cortex-M4F core and a 3D GPU. The Verdin Mini SoM provides 2GB/1GB RAM and a 16GB/8GB/4GB eMMC.

The Verdin Plus is based on the NXP i.MX 8M Plus SoC. This SoC features four ARM Cortex-A53 cores, one ARM Cortex-M7F core, a NPU and a 3D GPU with OpenCL support. The Verdin Plus SoM provides 4GB RAM and 32GB eMMC.

Both SoM feature the same 260 pin SoDIMM card edge connector with a 0.5mm pitch that is commonly used by DDR4 memory modules. Matching sockets are sold by various manufacturers.

The SoM are designed to be mounted on carrier boards that provide power supply and peripherals. While the Verdin Mini and Verdin Plus SoM share the exact same form factor and the same 260 pin card edge connector, they are not entirely pin compatible due to the differences in functionality. However, it is possible to design carrier boards that can accept both modules. Toradex uses the following classification for pin compatibility:

- *Always Compatible* - these interfaces are always present on each SoM of the Verdin family.
- *Reserved* - these interfaces are defined and reserved across all SoMs of the Verdin family but could be missing on some of them.
- *Module Specific* - these interfaces are not guaranteed to be functionally and electrically compatible between different SoM of the Verdin family.

Examples (not all interfaces are listed):

- The Gigabit Ethernet, USB 2.0 OTG, USB 2.0 Host, I2C-1 interfaces are *Always Compatible* as all Verdin SoM provice it.
- The RGMII, HDMI interfaces are *Reserved*. On Verdin SoMs providing the respective interface the signals are present on the respective pins of the connector otherwise the pins are not connected.
- The MIPI CSI-2, LVDS interfaces are *Module Specific*. This means that the pins assigned to these interfaces on some Verdin SoM can be used for different interfaces on other Verdin SoM.

This illustration form the [Verdin Family Specification](https://docs.toradex.com/109262-verdin-family-specification.pdf) depicts the defined interfaces:

![verdin-module-architecture](../artwork/verdin-module-architecture.png "Verdin Module Architecture")

For the design of a carrier board that is compatible with all SoM of the Verdin family, only the *Always Compatible* and *Reserved* interfaces should be used.

Verdin SoM are available in different configurations

- **Verdin Mini**
  - **Verdin iMX8M Mini Quad 2GB WiFi/BT**
    (NXP® i.MX 8M Mini, 4x Arm Cortex™-A53, 1.6 GHz (A53), 400 MHz (M4F), 2GB LPDDR4 (32-bit), 16GB eMMC, Gigabit with AVB Ethernet)
  - **Verdin iMX8M Mini Quad 2GB**
    (NXP® i.MX 8M Mini, 4x Arm Cortex™-A53, 1.6 GHz (A53), 400 MHz (M4F), 2GB LPDDR4 (32-bit), 16GB eMMC, Gigabit with AVB Ethernet)
  - **Verdin iMX8M Mini DualLite 1GB WiFi/BT**
    (NXP® i.MX 8M Mini, 2x Arm Cortex™-A53, 1.6 GHz (A53), 400 MHz (M4F), 1GB LPDDR4 (32bit), 8GB eMMC, Gigabit with AVB Ethernet)
  - **Verdin iMX8M Mini DualLite 1GB**
    (NXP® i.MX 8M Mini, 2x Arm Cortex™-A53, 1.8 GHz (A53), 400 MHz (M4F), 1GB LPDDR4 (32bit), 4GB eMMC, Gigabit with AVB Ethernet)
- **Verdin Plus**
  - **Verdin iMX8M Plus Quad 4GB WiFi/BT**
    (NXP® i.MX 8M Plus, 4x Arm Cortex™-A53, 1.6 GHz (A53), 800 MHz (M7F), 4GB LPDDR4 (32 bit), 32GB eMMC, Gigabit with TSN (+2nd RGMII) Ethernet)
  - **Verdin iMX8M Plus Quad 4GB**
    (NXP® i.MX 8M Plus, 4x Arm Cortex™-A53, 1.6 GHz (A53), 800 MHz (M7F), 4GB LPDDR4 (32 bit), 32GB eMMC, Gigabit with TSN (+2nd RGMII) Ethernet)

## Verdin Development Board

The Verdin Development Board facilitates develoment with the Verdin SoM. It can accommodate Verdin Mini and Verdin Plus SoM and provides all interfaces of the Verdin family architecture.

This section outlines the most important features of the Verdin development board. The Toradex website provides a [datasheet](https://docs.toradex.com/109463-verdin_development_board_datasheet_v1.1.pdf) with a detailed description of the board.

### Board Layout

The illustration shows the layout of the Verdin development board version 1.1.

![verdin-dev-board](../artwork/verdin-dev-board-layout.png "Verdin Development Board")

#### Development Board Connectors

Overview of the most important development board connectors:

- X1 Verdin SoM
- X9 Power Out
- X11 Power Out
- X13 Analog Audio Out (SPEAKER OUT Stereo, 3-pin header)
- X14 Analog Audio Out (AUX OUT)
- X20 Analog Audio Out (HEADPHONE OUT)
- X21 Analog Audio In (AUX IN)
- X22 Analog Audio In (MIC IN)
- X25 Ethernet 0 (Verdin Mini and Verdin Plus)
- X28 Analog Audio Out (SPEAKER OUT Mono, screwless connector)
- X29 Analog Audio Out (SPEAKER OUT Mono, 2-pin header)
- X33 Mini PCIe
- X34 USB-C DRP/DRD (Dual-Role-Power/Data)
- X35 Ethernet 1 (Verdin Plus only)
- X36 Nano SIM Card
- X37 HDMI Output (Verdin Plus only)
- X47 MIPI CSI Input
- X48 MIPI DSI Output
- X49 ADC
- X50 RS485 (UART 1)
- X51 RS232 (UART 2)
- X52 Module-specific Mezzanine Board Connector
- X53 Dual USB-A Host
- X55 SD Card (4-bit SDIO)
- X56 JTAG
- X57 Power (screw terminals)
- X58 Power (barrel connector)
- X59 CAN1
- X60 CAN2
- X66 USB-C Debug Connector

##### Verdin Module Connector (X1)

The X1 connector accepts Verdin Mini or Verdin Plus modules. The module snap into the connector which holds it in place. It can be necessary to gently push down on the module and push the tabs on either side of the module into their respective notches. If additional mechanical security is required the module can be screwed down into the terminals on the development board with two M3 screws.

##### Power Connectors (X57, X58)

The power connectors accept input voltages between 7V and 24V DC +/- 10%.

A standard wall power supply providing 1.5A current is sufficient to power the development board with the module installed.

In standby mode the board draws 3mA. When powered up and settled the board draws approximately 250mA.

The development board does not power on automatically when power is applied through either one of the power connectors. To power on the board push the `SW2 On/Off` button.

As of the time of this writing (October 2022), Toradex ships the development board without over voltage, over current, under voltage and reverse voltage protection as the protection device IC25 (LTC4368) cannot be sourced due to parts shortages.

##### Debug Connector (X66)

The USB-C debug connector X66 provides access to the development board's debug functions. The debug functions are provided through an FTDI FT4232HL device. On a Linux system the FT4232HL can be enumerated using:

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

To access the Cortex-A53 console with the terminal program `minicom` use:

```bash
$ minicom -D /dev/ttyUSB3
Welcome to minicom 2.8

OPTIONS: I18n 
Compiled on May 26 2022, 00:00:00.
Port /dev/ttyUSB5, 14:30:23

Press CTRL-A Z for help on special keys

verdin-imx8mm-07201789 login: 
```

Enter `root` on the login prompt:

```bash
verdin-imx8mm-07201789 login: root
Last login: Tue Oct 18 21:21:12 UTC 2022
root@verdin-imx8mm-07201789:~# 
```

The default Toradex Linux distribution has no password set for `root`.

##### Video Output Connectors (X37, X48)

The development board provides two video output connectors:

- X37 HDMI
- X48 MIPI DSI

The HDMI connector is only active when a Verdin Plus module is installed in the X1 connector since only the Verdin Plus module provides HDMI output. Verdin Mini modules only provide a single MIPI DSI video output.

A MIPI DSI compliant display can be connected to the X48 connector. Alternatively, the [Toradex MIPI DSI to HDMI adapter board](https://www.toradex.com/accessories/dsi-to-hdmi-adapter) can be plugged into the X48 connector to provide HDMI video output for the Verdin Mini modules or to provide an addtional HDMI output to the Verdin Plus modules.

##### Ethernet Connectors (X25, X35)

The development board provides two Ethernet RJ45 connectors: `X25` and `X35`. `X25` corresponds to `etho0` and `X35` to `eth1` for a Linux operating system. `eth0` is available on Verdin Mini and Verdin Plus modules. `eth1` is only available on Verdin Plus modules.

##### USB-C DRP/DRD Connector (X34)

`X34` provides access to the i.MX8 SoC's USB 1 port. While the connector is USB-C connector the port can only operate in USB 2.0 mode. USB 3.x super-speed is not supported.

The i.MX8 USB 1 port is a USB OTG port that can operate in host or device mode. USB OTG only applies to USB Micro-AB or the (obsolete) USB Mini-AB connectors. While USB-C provides similar functionality called dual-role power / dual-role data (DRP/DRD) the electrical function is different. Hence, the development board incorporates a TUSB321AI chip to handle the DRP/DRD for the USB-C port correctly and translate the signals for the i.MX8 USB port.

The `X34` USB port also provides the i.MX8 serial download functionality for the chip's recovery mode.

##### USB-A Host Connectors (X53)

The `X53` connector features two USB-A host ports. These ports are provoded by a 4-port Microchip USB5744T-I/2G USB 3.x hub. The hub uplinks to the USB 2 port of the i.MX8 SoC. Only 3 of the 4 ports of the hub are used:

- Port 1 - not connected
- Port 2 - USB-A host connector (X53)
- Port 3 - USB-A host connector (X53)
- Port 4 - Mini PCIe connector (X33)

Dependent on the Verdin module the USB-A ports can provide up to USB super-speed up to 5 GBit/s. The Mini PCIe connector provides USB 2.0 speeds only.

##### SD Card Connector (X55)

Inserting a bootable SD card into `X55` boots the SoM from the card. Booting from SD card takes precedence over booting from the eMMC on the SoM therefore the SD card can be used to recover a system with a partially corrupt eMMC image.

##### Module-specific Mezzanine Board Connector (X52)

This connector allows the addition of a mezzanine board for any module-specific interfaces.

Toradex currently provides one [mezzanine board](https://www.toradex.com/accessories/verdin-imx8m-plus-mezzanine) for the Verdin Plus SoM.

#### Development Board Buttons

##### Power On/Off (SW2)

A short push (<1s) of the button turns the board on. A long push (>3s) turns the board off.

##### Reset (SW1)

Pushing and releasing the button while the board is powered on, resets the devices including the Verdin SoM. Development board and SoM go out of reset after the button is released and the SoM starts its boot process.

##### Recovery (SW3)

Pushing and holding the button while the development board is powered down and the powering on the board using `SW2` Power On/Off starts the SoM in recovery mode. In recovery mode the SoM can be bootstrapped using the serial download protocol.
