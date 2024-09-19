![ibeeto](../artwork/ibeeto-logo.png "ibeeto")

# Thayer FreeRTOS Application Development

Documentation and instructions on how to develop FreeRTOS applications for the Cortex M7 core.

## Table of Contents

- [History](#history)
- [Filesystem Layout](#filesystem-layout)
- [Building and Executing from the Command Line](#building-and-executing-from-the-command-line)
  - [Building](#building)
    - [Building with the FreeRTOS Build Script](#building-with-the-freertos-build-script)
    - [Application Build Scripts](#application-build-scripts)
    - [Executing](#executing)
- [Application Development with Visual Studio Code (VSCode)](#application-development-with-visual-studio-code-vscode)
  - [Launching VSCode](#launching-vscode)
  - [Building the Weighpoint Application](#bulding-the-weighpoint-application)
  - [Debugging the Weighpoint Application](#debugging-the-weighpoint-application)
    - [Connecting the J-Link Debug Probe](#connecting-the-j-link-debug-probe)
    - [Debugging from VSCode](#debugging-from-vscode)
    - [Debugging with RPMsg](#debugging-with-rpmsg)
- [Application Source Code](#application-source-code)
  - [Logging](#logging)
  - [Configuration](#configuration)
  - [Main Function](#main-function)
  - [FreeRTOS Tasks](#freertos-tasks)

## History

Version     | Date       | Author             | Description
----------- | ---------- | ------------------ | -------------------------------------------
1.0         | 2023/05/11 | Rudolf J Streif    | Initial Version

## Filesystem Layout

The FreeRTOS application source code, the FreeRTOS SDK, and the toolchain are located in `ts-weighpoint/firmware`:

- `sdk` - FreeRTOS SDK
- `src` - Application source code
- `toolchains` - Toolchains

It is possible to have multiple toolchains for differnt target architectures. Currently, only the toolchain for Cortex M cores is installed: `arm-gnu-toolchain-12.2.rel1-x86_64-arm-none-eabi`. The `src` directory contains the subdirectory `weighpoint` with the source code of the Weighpoint M core application.

The Weighpoint FreeRTOS application is a multi-tasking application handling receiving and transmitting via RPMsg and receiving and transmitting CAN messages.

## Building and Executing from the Command Line

This section describes on how to build the application using the Linux command line, transfer the application to the target system and then executing it. To modify the application source code you can use any editor and then these processes to build, transfer and execute the application.

### Building

#### Building with the FreeRTOS Build Script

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

#### Application Build Scripts

The build script `tools/fbuild.sh` executes building the FreeRTOS application by calling either the `build_ddr_debug.sh` or `build_ddr_release.sh` application build scipts in the `armgcc` subdirectory. You can call these scripts directly. However, before building the variable `ARMGCC_DIR` must be set to point to the toolchain:

```bash
export ARMGCC_DIR=/<path-to>/ts-weighpoint/firmware/toolchains/arm-gnu-toolchain-12.2.rel1-x86_64-arm-none-eabi
```

The path must be an absolute path.

To build change to the `argmgcc` directory and execute the build script. After building the firmware binaries are located in a subdirectory called `ddr_debug` for the debug build and `ddr_release` for the release build. The build scripts build two binaries:

- `weighpoint_rtos_imxcm7.bin`: Direct load binary to be copied directly to the start address in memory
- `weighpoint_rtos_imxcm7.elf`: ELF binary for loading with an ELF loader

### Executing

To execute the firmware binary it must be copied to the Weighpoint target system's `/boot` directory. For that purpose the `tools` directory contains the script `targetcopy.sh`. From the `ts-weighpoint` directory execute:

```bash
tools/targetcopy.sh root firmware/src/weighpoint/armgcc/ddr_debug/weighpoint_rtos_imxcm7.bin /boot/rproc_fw.ddr.bin
```

The script uses the `scp` command and expects the following parameters:

- *user* - name of the user to log in under
- *source file* - the file to copy
- *destination* - the destination name/directory to copy the file to

Since the u-boot bootloader for the Linux system also loads the firmware into the M core the *destination* must be `/boot/rproc_fw.ddr.bin`. The u-boot bootloader expects exactly that firmware file otherwise it cannot find and load it.

The firmware is loaded into the M core when the system boots. To load a new firmware after copying it to the system reboot the system.

## Application Development with Visual Studio Code (VSCode)

VSCode is an extensible IDE suitable for many software development tasks. We have integrated building and debugging the Weighpoint firmware application with VSCode. It can be obtained from the [Visual Studio Code](https://code.visualstudio.com/) website. Instructions on how to download and install VSCode can be found on the [Download Visual Studio Code](https://code.visualstudio.com/Download) page. While VSCode is avaialble for Windows, Linux, and MacOS only Linux is supported for buidling and debugging the Weighpoint firmware application.

For debugging a Segger J-Link debug probe is also required. An overview over the probes can be found on Segger's [J-Link Debug Probes](https://www.segger.com/products/debug-probes/j-link/) web page. Segger sells different variants of the J-Link debug probe which mostly differ in speed, supported target voltages, and host interfaces. The most versatile variant is the *J-Link Pro" which also has an Ethernet host interface next to the USB host interface.

### Launching VSCode

On Linux platforms VSCode can be launched from the command line using `code` or from the application menu. Launching code from the `ts-weighpoint` directory with

```bash
code .
```

automatically reads the workspace definition for the project.

Using the GNU ARM debugger requires Python 3.8 installed on your Linux system and also for the environment variables `PYTHONHOME` and `PYTHONPATH` to be set to point to the Python 3.8 installation directories to find particular Python modules. For typical Linux distributions that can be accomplished with

```bash
export PYTHONPATH=/usr/lib64/python3.8
export PYTHONHOME=/usr/bin/python3.8
```

before starting VSCode.

We have also included the script `ts-weighpoint/tools/vscode.sh` which sets these variables and then starts VSCode from the `ts-weighpoint` directory.

After starting VSCode shows the project directory outline on the left and its welcome screen on the right.

![vscode-startup](../artwork/vscode-startup.png "Visual Studio Code Startup")

### Bulding the Weighpoint Application

There are three tasks defined for building the Weighpoint application and cleaning the build directory:

- *Weighpoint M7 Firmware: DDR Debug* - debug build for DDR
- *Weighpoint M7 Firmware: DDR Release* - release build for DDR
- *Weighpoint M7 Firmware: Clean* - clean build directory

You can access these tasks from the menu *Terminal* -> *Run Task*. VSCode shows a list with the tasks on top of the screen. Click on the task to execute and the *Terminal* window shows the task output:

```bash
 *  Executing task: /develop/projects/thayer/ts-weighpoint/firmware/src/weighpoint/armgcc/build_ddr_debug.sh 

-- TOOLCHAIN_DIR: /develop/projects/thayer/ts-weighpoint/firmware/toolchains/arm-gnu-toolchain-12.2.rel1-x86_64-arm-none-eabi
-- BUILD_TYPE: ddr_debug
-- TOOLCHAIN_DIR: /develop/projects/thayer/ts-weighpoint/firmware/toolchains/arm-gnu-toolchain-12.2.rel1-x86_64-arm-none-eabi
-- BUILD_TYPE: ddr_debug
-- The ASM compiler identification is GNU
-- Found assembler: /develop/projects/thayer/ts-weighpoint/firmware/toolchains/arm-gnu-toolchain-12.2.rel1-x86_64-arm-none-eabi/bin/arm-none-eabi-gcc
-- The C compiler identification is GNU 12.2.1
-- The CXX compiler identification is GNU 12.2.1

[...]

Memory region         Used Size  Region Size  %age Used
    m_interrupts:         680 B         1 KB     66.41%
          m_text:       59776 B      2047 KB      2.85%
          m_data:       45544 B         2 MB      2.17%
         m_data2:          0 GB        12 MB      0.00%
[100%] Built target weighpoint_rtos_imxcm7.elf
 *  Terminal will be reused by tasks, press any key to close it. 
```

### Debugging the Weighpoint Application

For on-target debugging a Segger [J-Link PRO Debug Probe](https://www.segger.com/products/debug-probes/j-link/models/j-link-pro/) and the Segger [9-Pin Cortex-M Adapter](https://www.segger.com/products/debug-probes/j-link/accessories/adapters/9-pin-cortex-m-adapter/) are required.

#### Connecting the J-Link Debug Probe

To connect the J-Link Debug Probe follow these steps:

- Connect the J-Link debug probe to your Linux host computer using the provided USB cable.
- Connect the 9-Pin Cortex-M Adapter to the J-Link Debug Probe by plugging the connector on the small PCB into the *Target* port on the J-Link.
- Connect the lose cable end of the 9-Pin Cortex-M adapter to the JTAG connector on your target board.

**Caution:** If your target board is a Toradex development board you have to remove jumpers on the board to disable the internal FTDI JTAG debugger on the board:

- Verdin Carrier Board: Remove the six jumpers labeled *X67 FTDI JTAG"
- Dhalia Carrier Board: Remove jumper JP6

Simultaneous use of the internal FTDI JTAG debugger and an external debugger is not allowed and might damage the carrier board and/or the debugger.

The JTAG connectors on the Toradex boards are:

- Verdin Carrier Board: X56
- Dhalia Carrier Board: X8

For a new J-Link Debugger Probe it is advised to check for firmware updates and download new firmware if available. The necessary tools are provided with the `ts-weighpoint` project. From the `ts-weighpoint` directory execute:

```bash
tools/JLink/JLinkConfigExe
```

![jlink-config](../artwork/jlink-config.png "J-Link Configuration Tool")

The configuration automatically detects connected J-Link debug probes. Select the probe and then click on the button *Update firmware of selected probes and programmers*. After confirming the update the *Log* message box shows the progress (in this case the probe was already programmed with the latest firmware version):

```bash
SEGGER J-Link Configuration V7.88a
Logging started @ 2023-05-11 17:18
Updating firmware of probe/ programmer 1 of 1 via USB (SN: 175103979)...Not updated, probe/ programmer firmware is already up to date.
```

To further test the J-Link debug probe use:

```bash
tools/JLink/JLinkGDBServerExe
```

The tool opens two windows *SEGGER J-Link GDB Server \<version\>* and *SEGGER J-Link GDB Server \<version\> Config*. In the configuration window set the following options:

- *Connection to J-Link* - USB (*Serial No. is only necessary if there are more than one J-Link debug probe connected)
- *Target Device* - MIMX8ML8_M7 (*Little Endian* should be selected by default)
- *Target Interface* - JTAG (Speed should be set automatically to *Fixed* at 4000 kHz)
- *GDB port* - 2331
- *SWO port* - 2332
- *Telnet port* - 2333

Click on *OK* to accept the settings.

![jlink-gdb-config](../artwork/jlink-gdb-config.png "J-Link GDB Server Configuration")

The probe should now connect to the target:

![jlink-gdb-main](../artwork/jlink-gdb-main.png "J-Link GDB Main Window")

If the connection to the target was successful the field next to *J-Link* says *Connected* and the bar turns green. The field next to *GDB* shows *Waiting for connection* which is expected since there is not GDB debugger connected to the server yet.

You can now exit the tool.

#### Debugging from VSCode

Debugging the Cortex-M7 core requires that the either the u-boot bootloader or the Linux system is running on the Cortex-A53 core. That is necessary because the Cortex-M7 core uses the DRAM. However, the DRAM can only be used after the DRAM controller has been initialized and is refreshing the DRAM. Therefore before starting a debug session make sure that the A53 cores are booted.

From the VSCode toolbar on the left click on *Run and Debug* (triangle symbol with a bug) or use the keyboard *Ctrl+Shift+D*. VSCode opens the debug view. On top of the debug view you can choose the debug configurations:

![vscode-debug-config](../artwork/vscode-debug-config.png "VSCode Debug Configurations")

The two configurations are:

- *Weighpoint M7 Firmware Debug Build & Launch*
- *Weighpoint M7 Firmware Debug Launch*

The former builds the application before loading it into the device and starting the debugger (default configuration). The latter only loads the application and starts the debugger without building it prior. Click on the green arrow triangle to build and launch the debugger.

In the *TERMINAL* window you first see the build process and then after the building has completed the startup of the J-Link GDB server. The display the switches to the *DEBUG CONSOLE* and to the source code of `weighpoint_main.c`.

![vscode-debug-startup](../artwork/vscode-debug-startup.png "VSCode Debug Startup")

The debugger automatically proceeds to the first instruction of the `main` function and then stops. The point where it is stopped is indicated by a yellow arrow next to the source code line number and the line in the source code is highlighted.

In the top bar a floating toolbar with debug controls appears:

![vscode-debug-toolbar](../artwork/vscode-debug-toolbar.png "VSCode Debug Toolbar")

The controls are:

- ![vscode-debug-toolbar-move](../artwork/vscode-debug-toolbar-move.png) Handle to move the floating toolbar
- ![vscode-debug-toolbar-reset](../artwork/vscode-debug-toolbar-reset.png) Reset device, reload program, and start from beginning
- ![vscode-debug-toolbar-continue](../artwork/vscode-debug-toolbar-continue.png) Continue program execution
- ![vscode-debug-toolbar-stepover](../artwork/vscode-debug-toolbar-stepover.png) Step over function
- ![vscode-debug-toolbar-stepinto](../artwork/vscode-debug-toolbar-stepinto.png) Step into function
- ![vscode-debug-toolbar-stepout](../artwork/vscode-debug-toolbar-stepout.png) Step out of function to next instruction of calling function
- ![vscode-debug-toolbar-restart](../artwork/vscode-debug-toolbar-restart.png) Restart program and start debugging from the beginning
- ![vscode-debug-toolbar-stop](../artwork/vscode-debug-toolbar-stop.png) End debug session

While the program is running the continue button turns into:

- ![vscode-debug-toolbar-pause](../artwork/vscode-debug-toolbar-pause.png) Pause debugging

While the programming is running the debug view does not show any information besides *Running* on the top of the *CALL STACK* section. Once the program is stopped the debug view is populated:

![vscode-debug-session-annotated](../artwork/vscode-debug-session-annotated.png "VSCode Debug Session")

The *VARIABLES* section automatically expands to show the *Local* variables.

The *CALL STACK* section shows the currently active tasks as well as the function in which the program was stopped.

Setting breakpoints can be done by clicking on the empty space left to the line number in a source window. Set and active breakpoints are indicated by red dots. A breakpoint can be disabled without removing it by either right clicking on its red dot and selecting *Disable Breakpoint* or by unchecking the check box next to the breakpoint in the *BREAKPOINTS* section of the debug view.

The *Debugger Console* shows the output of the GDB debugger. Below the output there is a command entry line through which you can issue GDB commands directly. Typically that would only be necessary if you need to issue a command that is not supported by the GUI.

*Note:* Attaching the debugger and halting the execution of the Cortex-M7 core also suspends execution on the Cortex-A53 cores. Once the M7 core is running the A53 cores resume execution too.

*Note:* Downloading the firmware program to the M7 core breaks the RPMsg communication between the A53 cores and the M7 core. For RPMsg to work the M7 core has to be started before the RPMsg Linux driver loads. Hence debugging RPMsg is not possible anymore after downloading the firmware application. The RPMsg task simply blocks waiting for the Linux driver to establish the link. It is possible to debug the M7 firmware application by following the procedure described in the next section.

#### Debugging with RPMsg

To debug the Cortex-M7 application with RPMsg enabled requires a special procedure where the u-boot bootloader is interrupted, the application is downloaded to the M7 core using the debugger and then the Linux system is booted. Follow these instructions to enable RPMsg debugging:

- Connect a termnial to the A53 core console port and another terminal to the M7 console port.
- Reboot the Linux system by either powering it off and on again or pressing the reset button.
- When u-boot starts and the prompt *Hit any key to stop autoboot:* appears on the console, interrupt the boot process by pressing any key.
- Now launch the debugger as described in the previous section.
- Ensure that all breakpoints are disabled so that the firmware can start and complete its initialization.
- Push the *continue* button in the debug toolbar. The firmware starts up. In the M7 console terminal you will see the output up to *INFO  [weighpoint_main.c](can_task:498) CAN ready...*.
- Start the Linux system by typing `run distro_bootcmd` on the u-boot prompt in the A53 console terminal. The Linux system boots.
- In the M7 console terminal you will see the RPMsg initialization messages up to *INFO  [weighpoint_main.c](rpmsg_task:262) Init: weighpoint*.

You can now use *pause* to halt the M7 core, set breakpoints, continue, step into functions etc. As long as you do not use *reset device* or *restart program* the RPMsg task will keep running and the link to the Linux system on the A53 core remains established. As soon as you restart the M7 firmware program or load a new program the link will be interrupted and you will have to follow the startup procedure again.

## Application Source Code

This section describes the source code for the Weighpoint firmware application.

### Source Code Modules

The source code for the application is located in `ts-weighpoint/firmware/src/weighpoint`. The application comprises the following source modules (in alphabetical order):

- `board.c` - Board initialization code
- `board.h` - Board configuration data and function prototypes for definitions in `board.c`
- `clock_config.c` - PLL configuration
- `clock_config.h` - Function prototypes for definitions in `clock_config.c`
- `FreeRTOSConfig.h` - FreeRTOS kernel configuration
- `fsl_iomux.h` - I/O multiplexer configuration for M7 core on i.MX8
- `pin_mux.c` - Pin multiplexer configuration
- `pin_mux.h` - Function prototypes for definitions in `pin_mux.c`
- `remoteproc.h` - Remote processor framework configuration
- `rpmsg_config.h` - Remote processor messaging (RPMsg) framework configuration
- `rsc_table.c` - Resource table configuration for use by Linux main processor
- `rsc_table.h`- Definitions and function prototypes for `rsc_table.c`
- `weighpoint_main.c` - Weighpoint firmware main module

The Weighpoint firmware main module `weighpoint_main.c` contains the code that is specific to the Weighpoint application. This module serves as the starting point for further application development and implementation. The other modules provide the hardware and software configuration.

### Logging

The application implements a logging mechanism using C preprocessor macros. The mechanism supports the logging levels:

- `NO_LOG` - logging turned off
- `ERROR_LEVEL` - error messages
- `INFO_LEVEL` - info messages
- `DEBUG_LEVEL` - debug messages

The logging level can be selected by setting the macro `LOG_LEVEL` to one of the logging levels above. This can be done by changing the assignment in the source file or by passing the `LOG_LEVEL` variable to the build command.

All messages are printed to the processor's serial console. Logging is useful for development when a serial console is attached to the board. For production builds it is prudent to turn off logging by setting `LOG_LEVEL` to `NO_LOG`. This also reduces the size of the firmware image as all logging statements are macros and will be removed when logging is not enabled.

The logging level `DEBUG_LEVEL` is the highest logging level. A higher logging level also enables all lower logging levels:

- `DEBUG_LEVEL` - debug, info, and error messages are printed
- `INFO_LEVEL` - info and error messages are printed
- `ERROR_LEVEL` - only error messages are printed

To insert logging statements into code, use these macros:

- `LOG_ERROR` - insert an error message
- `LOG_INFO` - insert an info message
- `LOG_DEBUG` - insert a debug message

Any of these macros can be used like C `printf` statements:

```bash
LOG_INFO("This is an info message");
LOG_ERROR("This is an error message. Reason: %s", reason);
LOG_DEBUG("Function returned code: %d", retval);
```

There is no need to add a newline to the end of the message as the macros add it automatically.

Log messages are prefixed with the log level, the source code module name, the function name, and the source line number in the form:

```bash
INFO  [weighpoint_main.c](main:255) This is an info message
ERROR [weighpoint_main.c](main:256) This is an error message. Reason: it's raining outside
DEBUG [weighpoint_main.c](main:260) Function returned code: 0
```

### Configuration

The Weighpoint FreeRTOS application can be configures through a couple of C preprocessor macros:

- `LOCAL_EPT_ADDR` - RPMsg endpoint address. This number corresponds to the `/dev/ttyRPMSG` device name. The default setting is `30` resulting in `/dev/ttyRPMSG30`.
- `CAN_IF` - CAN bus controller index. Can be either `1` or `2` for the two CAN bus controllers of the SoC. The default setting is `1`. Changing it will also require to change the Linux device tree.
- `USE_CANFD` - Enable CAN FD mode. Can be either `0` for Classical CAN or `1` for CAN FD. The default setting is `0`. Requires that the entire CAN bus is CAN FD capable.
- `RX_MB_DEFAULT_FILTER` - Sets the default CAN indentifier filter.
- `RX_MB_DEFAULT_MASK` - Sets the default CAN indentifier mask.
- `RX_DELAY` - Sets the CAN receive task interval. The default is 500ms.

### Main Function

The Weighpoint application main function `int main(void)` initializes the hardware and starts the tasks:

```bash
int main(void)
{
    /* Initialize standard SDK demo application pins */
    /* M7 has its local cache and enabled by default,
     * need to set smart subsystems (0x28000000 ~ 0x3FFFFFFF)
     * non-cacheable before accessing this address region */
    BOARD_InitMemory();

    /* Board specific RDC settings */
    BOARD_RdcInit();

    BOARD_InitBootPins();
    BOARD_BootClockRUN();
    BOARD_InitDebugConsole();

    copyResourceTable();


    /* Print the initial banner */
    LOG_INFO("");
    LOG_INFO("Thayer Scale Weighpoint FreeRTOS Application [%s %s]", __DATE__, __TIME__);

    /**/

    /* Create processing tasks */
    if (create_task_rpmsg()) goto error;
    LOG_INFO("Started RPMsg Task");
    if (create_task_can()) goto error;
    LOG_INFO("Started CAN Task");

    // start scheduler
    vTaskStartScheduler();
    // scheduler only returns on error

error:
    LOG_ERROR("Failed to start FreeRTOS\r\n");
    for (;;)
        ;
}
```

The function first initializes the hardware calling:

- `BOARD_InitMemory()` - initialize and configure memory
- `BOARD_RdcInit()` - initialize Resource Domain Controller (RDC)
- `BOARD_InitBootPins()` - initialize pin multiplexer
- `BOARD_BootClockRUN()` - configure clock PLLs
- `BOARD_InitDebugConsole()` - initialize debug console using UART
- `copyResourceTable()` - copies resource table to VRING memory for Linux OS on A53 cores

Then a startup banner is printed to the debug console. The startup banner includes the date and time when the application was built. That assists in distinguishing application versions.

After that the Weighpoint application tasks are started. Once the tasks are started sucessfully the FreeRTOS scheduler is started to begin dispatching tasks. The call to `vTaskStartScheduler()` only returns if there was an error.

The end of the function catches any error during startup.

### FreeRTOS Tasks

FreeRTOS is a multi-tasking realtime operating system. The `main` function initializes the hardware and the tasks. At the end of the `main` function the call `vTaskStartScheduler()` starts the FreeRTOS scheduler which then dispatches tasks when they are ready to run. The Weighpoint application runs the following tasks:

- `IDLE` - This is the FreeRTOS system idle task which is active when no other task is running.
- `Tmr Svc` - FreeRTOS software timers.
- `CAN_TASK` - Weighpoint task for receiving messages from the CAN bus.
- `RPMSG_TASK` - Weighpoint task for receiving messages via RPMsg.

The `IDLE` task is part of the FreeRTOS kernel code. It is running the scheduler which continuously check the task queue for tasks are ready to run. If so it removes the task from the queue and dispatches it to the CPU core for execution.

The `Tmr Svc` task implements the FreeRTOS software timers. Software timers can be used to run functions once after a period of time has expired (one-shot timer) or repeatedly every time a timeout has expired (periodic timers). Time is measured in ticks. The default per tick is 1 ms. The tick rate can be changed by setting `configTICK_RATE_HZ` in `FreeRTOSConfig.h`. The tick rate also controls the scheduler time slice. Every time a tick expires the scheduler is called to check if tasks with a higher task priority than the current one are ready to run. Setting the tick rate to a higher frequency provides more granularity but increases processor load for running the schedulure and task switching. The [FreeRTOS Software Timers](https://www.freertos.org/RTOS-software-timer.html) documentation provides details about the software timer functionality. When a software timer expires the timer service task calls a callback function provided with the creation of the timer. It is important that the callback task does not block (waiting on I/O etc) otherwise other timers might get delayed. If the execution of the callback consumes more time than the tick period other tasks might get delayed too. The Weighpoint application currently does not use sofware timers. However, the timer service is enabled to provide the functionality. The timer service task does not consume any processing cycles if there are no active timers. Software timers can be configured through these settings in `FreeRTOSConfig.h`:

- `configUSE_TIMERS` - `0`: disable software timers, `1`: enable software timers (when software timers are disabled the `Tmr Svc` task is not started)
- `configTIMER_TASK_PRIOIRTY` - timer task priorty, default `2`, lowest priority is `0` which is reserved for the idle task, highest priority is `5` (`configMAX_PRIORITIES`)
- `configTIMER_QUEUE_LENGTH` - maximum number of software timers that can be active (default `10`)
- `configTIMER_TASK_STACK_DEPTH` - stack size for the timer task (default setting appropriate for most cases)

The `CAN_TASK` responds to interrupts received from the CAN hardware when new CAN messages have been received.

The `RPMSG_TASK` responds to interrupts received from the RPMsg framework when messages have been received from the Linux operating system running on the A53 main cores.

FreeRTOS tasks are created by calling

```bash
BaseType_t xTaskCreate( TaskFunction_t pvTaskCode,
                        const char * const pcName,
                        configSTACK_DEPTH_TYPE usStackDepth,
                        void *pvParameters,
                        UBaseType_t uxPriority,
                        TaskHandle_t *pxCreatedTask
                      );
```

The parameters are:

- `pvTaskCode` - pointer to the task function
- `pcName` - descriptive name of the task (mostly useful to identify the task when degugging, can also be used to retrieve a task handle by name)
- `useStackDepth` - the number of words (not workds) to allocate for use as the task's stack
- `pvParameters` - pointer to the task parameters, this can be any data type including structures
- `uxPriority` - task priority
- `pxCreatedTask` - pointer to a variable for xTaskCreate to return the task handle

The return values of `xTaskCreate` are:

- `pdPass` - task sucessfully created
- `errCOULD_NOT_ALLOCATE_MEMORY` - memory for task stack could not be allocated

The skeleton for the task function is:

```bash
void vTaskCode(void *pvParameters)
{
   parameter_t *parameters = (parameter_t *)pvParameters;

   // parameters is a struct -> access parameters
   uint32_t field1 = parameters->field1;

   // task loop
   for ( ;; )
   {
      // task code goes here
   }
}
```

A task must always have an endless task loop. Returning from a task is an error.

The Weighpoint application task code is:

- RPMsg Task:
  - `create_task_rpmsg` - create RPMsg task
  - `rpmsg_task` - RPMsg task function
- CAN Task:
  - `create_can_task` - create CAN task
  - `can_task` - CAN task function

