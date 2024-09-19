![ibeeto](../artwork/ibeeto-logo.png "ibeeto")

# Thayer Scale Weighpoint Yocto Project Software Development Kit (SDK)

Instructions for the Yocto Project Software Development Kit (SDK).

## Table of Contents

- [Thayer Scale Weighpoint Yocto Project Software Development Kit (SDK)](#thayer-scale-weighpoint-yocto-project-software-development-kit-sdk)
  - [Table of Contents](#table-of-contents)
  - [History](#history)
  - [SDK Variants](#sdk-variants)
  - [Installation Prerequisites](#installation-prerequisites)
  - [Platform Development SDK](#platform-development-sdk)
    - [Platform Development SDK Installation](#platform-development-sdk-installation)
    - [SDK Environment Initialization](#sdk-environment-initialization)
    - [Building Applications with the Standalone SDK](#building-applications-with-the-standalone-sdk)
      - [Simple C Application](#simple-c-application)
      - [Using a Makefile](#using-a-makefile)
      - [Using CMake](#using-cmake)
    - [Target Deployment](#target-deployment)
    - [Remote On-Target Debugging](#remote-on-target-debugging)
  - [Qt Application Development SDK](#qt-application-development-sdk)
    - [Qt Application Development SDK Installation](#qt-application-development-sdk-installation)
    - [QtCreator Integration](#qtcreator-integration)
      - [Device Setup](#device-setup)
      - [Kit Setup](#kit-setup)
        - [CMake Configuration](#cmake-configuration)
        - [Qt Version Configuration](#qt-version-configuration)
        - [Compiler Configuration](#compiler-configuration)
        - [Debugger Configuration](#debugger-configuration)
        - [Kit Assembly](#kit-assembly)
      - [Application Development](#application-development)
      - [Graphical Applications](#graphical-applications)
      - [Target Installation](#target-installation)

## History

Version     | Date       | Author             | Description
----------- | ---------- | ------------------ | -------------------------------------------
1.0         | 2023/03/31 | Rudolf J Streif    | Initial Version
1.1         | 2024/03/01 | Rudolf J Streif    | Added SDK Variants section, renamed "Standalone SDK" to "Platform SDK"

## SDK Variants

We are distinguishing the following SDK variants:

- *Platform Development SDK*
- *Qt Application Development SDK*

The *Platform Development SDK* targets system developers in charge of writing middleware, services, libraries, and other software in support of the platform. These developers commonly use C or C++ as their main programming language, albeit the SDK is of course not limited to those. The SDK comprises all necessary development tools e.g. compilers, linkers, assemblers, build systems such as *make*, *cmake*, etc. The SDK is commonly used with editors and executing builds from the command line. Integration with IDEs such as VSCode, Eclipse, etc. is possible and at the discretion and subject to developer preferences.

The *Qt Application Development SDK* targets application developers using Qt. Since Qt supports developing applications for different platforms and systems and provides abstraction layers for system dependent components, the SDK only contains the platform-dependent components that are necessary to support Qt. In general, application developers are discouraged to use system-dependent component, libraries, APIs etc. unless they are abstracted through the appropriate Qt wrappers.

## Installation Prerequisites

To use the SDK you need the following items:

- For platform (system) development: SDK installer: `ts-weighpoint-glibc-x86_64-core-image-weighpoint-dev-cortexa53-verdin-imx8mp-toolchain-1.0.sh`
- For Qt application development with QtCreator: SDK installer: `ts-weighpoint-glibc-x86_64-core-image-weighpoint-qt-sdk-cortexa53-verdin-imx8mp-toolchain-1.0.sh`

The SDK installers can be built with the build script `ts-weighpoint/tools/build.sh`. Choose option

- *3) platform sdk* for the Platform Development SDK or option
- *4) qt application sdk* for the Qt Application Development SDK

when the build script asks *Please choose the image type to build*. The installers are placed into the directory `ts-weighpoint/build/deploy/sdk`. The SDK installers are self-extracting archives.

## Platform Development SDK

This section describes how to install and use the Platform SDK. If you would like to use the Qt Application Development SDK refer to the section [Qt Application Development SDK](#qt-application-development-sdk).

### Platform Development SDK Installation

To install the Platform Development SDK, extract the SDK by running:

```bash
./ts-weighpoint-glibc-x86_64-core-image-weighpoint-dev-cortexa53-verdin-imx8mp-toolchain-1.0.sh
```

The default directory is the same target directory for either standalone SDK and Qt development SDK. If you are using both you may want to choose different directories. You can change the directory to any directory you wish, but for the remainder of this document we assume that you installed the SDK into your home directory by setting the installation directory to:

```bash
$ ./ts-weighpoint-glibc-x86_64-core-image-weighpoint-dev-cortexa53-verdin-imx8mp-toolchain-1.0.sh 
Thayer Scale WeighPoint Distribution SDK installer version 1.0
==============================================================
Enter target directory for SDK (default: /opt/ts-weighpoint/1.0): ~/ts-weighpoint/sdk/1.0

```

The installer shows the full SDK installation path and asks to continue.

### SDK Environment Initialization

Before you can use the SDK you have initialize your shell environment for use with the SDK by sourcing the SDK setup script:

```bash
source ${HOME}/ts-weighpoint/sdk/1.0/environment-setup-cortexa53-tswp-linux
```

You have to source the environment for every new shell you are using.

The script exports a series of environment variables that facilitate the use of the SDK. You can list them with `env | grep ts-weighpoint`.

### Building Applications with the Standalone SDK

Once you have initialized an SDK in a command shell you can use it for software development pretty much like you would do it for building applications for your build host natively. The SDK provides all the necessary tools, also collectively referred to as *toolchain*, for building applications including the C/C++ compiler, the linker, debugger, make, cmake, autotools etc. The SDK is primarily for building C/C++ applications however other tools such as python3 are available too.

#### Simple C Application

Let's consider a simple C application that calculates the terms of the Fibonacci series, `fibonacci-app.c`:

```bash
/* Simple application to calculate the terms of the Fibonacci series
 * (c) 2019 Rudolf J Streif, rudolf.streif@ibeeto.com
 */

#include<stdio.h>

int main()
{
   unsigned int ret = 0, n, first = 0, second = 1, next;

   while (!ret) {
      printf("Enter the number of terms: ");
      ret = scanf("%d",&n);
   }

   printf("First %d terms of Fibonacci series are:\n",n);

   for (unsigned int c = 0 ; c < n ; c++)
   {
      if (c <= 1)
         next = c;
      else
      {
         next = first + second;
         first = second;
         second = next;
      }
      printf("%d ", next);
   }
   printf("\n");

   return 0;
}
```

From within your SDK shell create the directory `fibonacci` in your home directory for the application and create the file `fibonacci-app.c` inside it:

```bash
mkdir ${HOME}/fibonacci
cd ${HOME}/fibonacci
${EDITOR} fibonacci-app.c
```

If the `EDITOR` variable is set in your environment (which it commonly is for Linux systems), the last command opens the editor. Copy the above source code into the editor and save the file.

Compile the application with:

```bash
${CC} fibonacci-app.c -g -o fibonacci-app
```

The environment variable `${CC}` points to the GNU C cross compiler of the SDK. Make sure that you always invoke the compiler using `${CC}`. The variable does not just contain the path the the compiler executable but also command line options setting machine, root file system etc.:

```bash
$ echo ${CC}
aarch64-tswp-linux-gcc -mcpu=cortex-a53 -march=armv8-a+crc -fstack-protector-strong -O2 -D_FORTIFY_SOURCE=2 -Wformat -Wformat-security -Werror=format-security --sysroot=/home/rstreif/ts-weighpoint/sdk/1.0/sysroots/cortexa53-tswp-linux
```

The options explained:

- `-mcpu=cortex-a53` - compile for ARM Cortex-A53 machine target
- `-march=armv8-a+crc` - compile for ARMv8 architecture
- `-fstack-protector-strong` - strong stack protection
- `-O2` - compiler optimization
- `-D_FORTIFY_SOURCE=2` - enable buffer overflow checks
- `-Wformat` - check calls to `printf`, `scanf` etc. for argument formats
- `-Wformat-security` - warn about functions that represent security problems
- `-Werror=format-security` - raise an error when functions with security problems are used
- `'sysroot=<sysroot>'` - target sysroot to compile and link against (containing header files and libraries for the target system)

#### Using a Makefile

Typically applications consist of more than just one source file. The SDK of course lets you use *make* and *makefiles* to build your application. For the sake of simplicity of these instructions consider the following `Makefile` for the above Fibonacci application:

```bash
# Makefile for the Fibonacci Application
# (c) 2019 Rudolf J Streif, rudolf.streif@ibeeto.com

# Files
SOURCES = fibonacci-app.c
OBJECTS = $(SOURCES:.c=.o)
EXEC = fibonacci-app

all: $(SOURCES) $(EXEC)

# Define extra flags here
debug: EXTRACFLAGS += -DDEBUG -g -O0
debug: ${SOURCES} ${EXEC}


$(EXEC): $(OBJECTS)
 $(CC) $(CFLAGS) $(EXTRACFLAGS) $^ -o $@

%.o : %.c
 $(CC) $(CFLAGS) $(EXTRACFLAGS) -c $<

install:
 install $(EXEC) $(DESTDIR)/usr/bin

clean:
 rm -rf $(OBJECTS) $(EXEC)
```

If you create `Makefile` in the same directory of your Fibonacci application you can run:

```bash
$ make
aarch64-tswp-linux-gcc  -mcpu=cortex-a53 -march=armv8-a+crc -fstack-protector-strong  -O2 -D_FORTIFY_SOURCE=2 -Wformat -Wformat-security -Werror=format-security --sysroot=/home/rstreif/ts-weighpoint/sdk/1.0/sysroots/cortexa53-tswp-linux  -O2 -pipe -g -feliminate-unused-debug-types   -c fibonacci-app.c
aarch64-tswp-linux-gcc  -mcpu=cortex-a53 -march=armv8-a+crc -fstack-protector-strong  -O2 -D_FORTIFY_SOURCE=2 -Wformat -Wformat-security -Werror=format-security --sysroot=/home/rstreif/ts-weighpoint/sdk/1.0/sysroots/cortexa53-tswp-linux  -O2 -pipe -g -feliminate-unused-debug-types   fibonacci-app.o -o fibonacci-app
```

It is of course entirely up to you hwo you write your Makefile meeeting the requirements of your application. However, you always need to use the proper environment variables of the SDK to invoke the tools:

- `${CC}` - C compiler
- `${CXX}` - C++ compiler
- `${CPP}` - C preprocessor
- `${AR}` - archiver (for creating libraries)
- `${LD}` - linker
- `${SDKTARGETSYSROOT}` - directory containing the target sysroot
- `${GDB}` - GNU debugger

#### Using CMake

Similar to using make and a Makefile using CMake only requires adding a `CMakeLists.txt` file to your source directory:

```bash
# Makefile for the Fibonacci Application
# (c) 2019 Rudolf J Streif, rudolf.streif@ibeeto.com

cmake_minimum_required(VERSION 3.10)

# set the project name
project(fibonacci-app)

# add the executable
add_executable(fibonacci-app fibonacci-app.c)

# add install
install(TARGETS fibonacci-app DESTINATION /usr/bin)
```

Build the application with the SDK:

```bash
$ mkdir build
$ cd build
$ cmake ..
-- Toolchain file defaulted to '/home/rstreif/ts-weighpoint/sdk/1.0/sysroots/x86_64-tswpsdk-linux/usr/share/cmake/OEToolchainConfig.cmake'
-- The C compiler identification is GNU 11.3.0
-- The CXX compiler identification is GNU 11.3.0
-- Detecting C compiler ABI info
-- Detecting C compiler ABI info - done
-- Check for working C compiler: /home/rstreif/ts-weighpoint/sdk/1.0/sysroots/x86_64-tswpsdk-linux/usr/bin/aarch64-tswp-linux/aarch64-tswp-linux-gcc - skipped
-- Detecting C compile features
-- Detecting C compile features - done
-- Detecting CXX compiler ABI info
-- Detecting CXX compiler ABI info - done
-- Check for working CXX compiler: /home/rstreif/ts-weighpoint/sdk/1.0/sysroots/x86_64-tswpsdk-linux/usr/bin/aarch64-tswp-linux/aarch64-tswp-linux-g++ - skipped
-- Detecting CXX compile features
-- Detecting CXX compile features - done
-- Configuring done
-- Generating done
-- Build files have been written to: /home/rstreif/fibonacci/build
```

CMake allows for easy use of a build directory separate from the sources. CMake automatically uses the environment set up by the SDK.

Now run from within the `build` directory:

```bash
$ make
[ 50%] Building C object CMakeFiles/fibonacci-app.dir/fibonacci-app.c.o
[100%] Linking C executable fibonacci-app
[100%] Built target fibonacci-app
```

### Target Deployment

Production and development images have SSH server installed. The application binary can be transferred to the target using `scp`:

```bash
scp -o IdentitiesOnly=yes -o StrictHostKeyChecking=no -i /<path-to>/root-sshkey fibonacci-app root@ts-weighpoint:fibonacci-app

```

The key `root-sshkey` can be found inside the build directory: `ts-weighpoint/deploy/keys`. Substitute `<path-to>` with the full path to the key file.

You can then either use SSH or the serial console to log into the system and start the application. Using SSH:

```bash
$ ssh -o IdentitiesOnly=yes -o StrictHostKeyChecking=no -i /<path-to>/root-sshkey root@ts-weighpoint
root@ts-weighpoint:~# ./fibonacci-app
Enter the number of terms: 5
First 5 terms of Fibonacci series are:
0 1 1 2 3
```

### Remote On-Target Debugging

You can debug applications running on the target device remotely with the GNU debugger *gdb*. For these instructions we are using the following components:

- `gdbserver` - server component of gdb to control the application to be debugged also referred to as *the inferior*; gdbserver is already installed on the target system.
- `gdb` - debugger running on the development host system for the target architecture; gdb is part of the SDK.
- `gdbgui` - a graphical user interface frontend for gdb running on the development host; gdbgui uses a web browser for its user interface

`gdbgui` provides an easy-to-use yet powerful graphical frontend for gdb. It can be downloaded and installed from <https://www.gdbgui.com>. You may want to add the path to `gdbgui` to your search path.

Follow these step to debug the Fibonacci application:

1. Log into the target system via SSH and start gdbserver with the application:

   ```bash
   $ ssh -o IdentitiesOnly=yes -o StrictHostKeyChecking=no -i /<path-to>/root-sshkey root@ts-weighpoint
   root@ts-weighpoint:~# gdbserver localhost:2345 /home/root/fibonacci-app
   ```

   The two parameters are:

   - `interface` - the interface on which gdpserver expects connections; in this example it is a TCP port specified through `<host>:<port>`; gdpserver ignores `<host>` part; only `<port>` is signficant.
   - `inferior` - the full path to the program to debug

2. From within a shell on the development host with the sourced SDK environment start gdbgui:

   ```bash
   gdbgui -g ${GDB}
   ```

   The parameter `-g` tells gdbgui which gdb to use. We are using the gdb of the SDK from the `${GDB}` environment variable. gdbgui launches, starts the debugger and opens its user interface in your default browser.

   ![GDBGUI User Interface](../artwork/gdbgui.png "GDBGUI User Interface")

3. Load the source file and connect to the GDB server on the target:

   - Using the down arrow next to the blue button *Load Binary* select *Connect to gdbserver* and enter the target host name or IP address and gdbserver port number in the form of `<target_ip>:<port>` e.g. `ts-weighpoint:2345`. The port number must match the port number you used for starting gdbserver on the target in step 1. Press *Enter* to establish the connection.

   - Click on the button *show filesystem* under the blue button *Load Binary*. In the field under the blue button *Fetch source files* enter the path to the `fibonacci-app.c` file e.g. `/home/<user>/fibonacci/fibonacci-app.c` (replace `<user>` with your user name) and press *Enter>* to load the file.

   You can now step through the program, set break points, examine variables etc.

   Since Fibonacci is an interactive application expecting the number of terms as a user input the program will block at the `ret = scanf("5d", &n)` instruction until you enter a number in the SSH shell from which you started gdbserver.

   ![GDBGUI User Interface](../artwork/gdbgui-active.png "GDBGUI User Interface")

   You can set and clear breakpoints by clicking on the line numbers in the code pane of the user interface.

## Qt Application Development SDK

This section describes how to install and use the Qt development SDK. If you would like to use the standalone SDK refer to the section [Platform SDK](#platform-development-sdk).

### Qt Application Development SDK Installation

To install the Qt Application Development SDK, extract the SDK by running:

```bash
./ts-weighpoint-glibc-x86_64-core-image-weighpoint-qt-sdk-cortexa53-verdin-imx8mp-toolchain-1.0.sh
```

The installer extracts the SDK by default into the directory `/opt/ts-weighpoint/1.0`. The default directory is the same target directory for either standalone SDK and Qt development SDK. If you are using both you may want to choose different directories. You can change the directory to any directory you wish, but for the remainder of this document we assume that you installed the SDK into your home directory by setting the installation directory to:

```bash
$ ./ts-weighpoint-glibc-x86_64-core-image-weighpoint-qt-sdk-cortexa53-verdin-imx8mp-toolchain-1.0.sh
Thayer Scale WeighPoint Distribution SDK installer version 1.0
==============================================================
Enter target directory for SDK (default: /opt/ts-weighpoint/1.0): ~/ts-weighpoint/qt-sdk/1.0
```

The installer shows the full SDK installation path and asks to continue.

### QtCreator Integration

QtCreator integration comprises two steps:

- *Device Setup* - Setup the parameters for deployment to the target device using SSH.
- *Kit Setup* - Setup the parameters for SDK, toolchain, etc.

#### Device Setup

The first step is to setup a device for QtCreator to deploy applications to it. In QtCreator, click on *Edit -> Preferences* and from the list on the left select *Devices*.

![QtCreator Device Setup](../artwork/qtcreator-devices-1.png "QtCreator Device Setup")

Click on the *Add...* button to add a new device. From the popup window choose *Remote Linux Device* and click on *Start Wizard*. Fill out the connection information:

![QtCreator Device Setup](../artwork/qtcreator-devices-2.png "Remote Device Connection")

The fields are:

- *The name to identify this connection:* - Choose any name you wish.
- *The device's host name or IP address:* - Use `ts-weighpoint` as the host name if the DHCP server of your network accepts host name announcements from devices, otherwise enter the device's IP address.
- *The device's SSH port number:* - Leave at the default `22` as that is what the Weighpoint system's SSH server's port number is set to.
- *The username to log into the device:* - Must be `root` as QtCreator deploys files to directories on the device that are only accessible to the root user.

Click on *Next* to enter the *Key Deployment Information*:

![QtCreator Device Setup](../artwork/qtcreator-devices-3.png "Key Deployment")

Browse to the private key for root in `ts-weighpoint/build/deploy/keys/root-sshkey`. The matching public key is deployed to the Weighpoint device when the image is built.

Click on *Next* and the wizard will show a summary page:

![QtCreator Device Setup](../artwork/qtcreator-devices-4.png "Summary")

Click on *Finish* to finalize the device setup. QtCreator will attempt to establish a connection to the device and test various functions. If all tests finish successfully, the dialog with the test output shows **Device test finished successfully**.

![QtCreator Device Setup](../artwork/qtcreator-devices-5.png "Device Connection Test")

Click on *Close* to dismiss the dialog.

#### Kit Setup

A *kit* in QtCreator terms is a development environment that contains an SDK to build for a target device. We are creating a kit that uses CMake to build.

##### CMake Configuration

Click on *CMake* and then select the *Tools* tab.Click on *Add* to create a new CMake configuration:

![QtCreator CMake Setup](../artwork/qtcreator-cmake-1.png "CMake Configuration")

For the *Path:* to CMake browse to the `cmake` executable of the Qt Development SDK: `/home/<user>/ts-weighpoint/qt-sdk/1.0/sysroots/x86_64-tswpsdk-linux/usr/bin/cmake`. Click on *Apply* to finish the setup.

##### Qt Version Configuration

Select *Kits*. Click on the *Qt Versions* tab. Click *Add...* and use the dialog to browse to the `qmake` executable of the SDK: `/home/<user>/ts-weighpoint/qt-sdk/1.0/sysroots/x86_64-tswpsdk-linux/usr/bin/qmake6`.

![QtCreator Qt Version Setup](../artwork/qtcreator-qtver-1.png "QtVersion Configuration")

##### Compiler Configuration

Click on the *Compilers* tab. Click *Add -> GCC -> C*:

![QtCreator Compiler Setup](../artwork/qtcreator-compiler-1.png "Compiler Configuration")

Fill out the fields as follows:

- *Name:* - GCC (C, TSWP YP SDK)
- *Compiler path:* - `/home/<user>/ts-weighpoint/qt-sdk/1.0/sysroots/x86_64-tswpsdk-linux/usr/bin/aarch64-tswp-linux/aarch64-tswp-linux-gcc` (or click on *Browse...*)

Leave the remainder of the settings unchanged.

Click on the *Compilers* tab. Click *Add -> GCC -> C++*:

![QtCreator Compiler Setup](../artwork/qtcreator-compiler-2.png "Compiler Configuration")

Fill out the fields as follows:

- *Name:* - GCC (C++, TSWP YP SDK)
- *Compiler path:* - `/home/<user>/ts-weighpoint/qt-sdk/1.0/sysroots/x86_64-tswpsdk-linux/usr/bin/aarch64-tswp-linux/aarch64-tswp-linux-g++` (or click on *Browse...*)

Leave the remainder of the settings unchanged.

##### Debugger Configuration

Click on the *Debuggers* tab. Click *Add*:

![QtCreator Debugger Setup](../artwork/qtcreator-debugger-1.png "Debugger Configuration")

Fill out the fields as follows:

- *Name:* - GDB (GDB, TSWP YP SDK)
- *Path:* - `/home/<user>/ts-weighpoint/qt-sdk/1.0/sysroots/x86_64-tswpsdk-linux/usr/bin/aarch64-tswp-linux/aarch64-tswp-linux-gdb` (or Click on *Browse...*)

Leave the remainder of the settings unchanged.

Select *Debugger*. Click on the *GDB* tab.

In the box *Additional Startup Commands* add:

```bash
set index-cache directory .cache/gdb`
set auto-load safe-path $debugdir:$datadir/auto-load:ts-weighpoint/qt-sdk
```

![QtCreator Debugger Setup](../artwork/qtcreator-debugger-2.png "Debugger Configuration")

##### Kit Assembly

Select *Kits*. Click on the *Kits* tab and then *Add* to create a new kit:

![QtCreator Kit Setup](../artwork/qtcreator-kit-1.png "Kit Configuration")

Fill out the fields as follows:

- *Name:* - ts-weighpoint
- *Device Type:* - Remote Linux Device
- *Device:* - ts-weighpoint (default for Remote Linux)
- *Build device:* - Local PC (default for Desktop)
- *Sysroot:* - `/home/<user>/ts-weighpoint/ts-weighpoint/qt-sdk/1.0/sysroots/cortexa53-tswp-linux` (or click on *Browse...*)
- *Compiler: C:* - GCC (C, TSWP YP SDK)
- *Compiler: C++:* - GCC (C++, TSWP YP SDK)
- *Debugger:* - GDB (GDB, TSWP YP SDK)
- *Qt version* - Qt 6.6.0 (TSWP YP SDK)
- *Qt mkspec* - [leave empty]
- *CMake Tool* - CMake (TSWP YP SDK)

Click on *Change...* next to *CMake Configuration:*:

![QtCreator Kit Setup](../artwork/qtcreator-kit-2.png "CMake Configuration")

In the dialog window add the following variable:

- `-DCMAKE_TOOLCHAIN_FILE:FILEPATH=/home/<user>/ts-weighpoint/qt-sdk/1.0/sysroots/x86_64-tswpsdk-linux/usr/share/cmake/Qt6Toolchain.cmake`

Click *OK* to dismiss the configuration dialog.

#### Application Development

From the QtCreator main window choose *File -> New Project*:

![QtCreator Application Development](../artwork/qtcreator-appdev-1.png "Application Development")

From the dialog choose *Qt Console Application* and then enter a project name and location:

![QtCreator Application Development](../artwork/qtcreator-appdev-2.png "Application Development")

Choose *CMake* as the build system:

![QtCreator Application Development](../artwork/qtcreator-appdev-3.png "Application Development")

Leave the *Translation File* setting as *\<none\>:

![QtCreator Application Development](../artwork/qtcreator-appdev-4.png "Application Development")

Choose *ts-weighpoint* as the kit to develop with:

![QtCreator Application Development](../artwork/qtcreator-appdev-5.png "Application Development")

The last page allows you to choose version control system. You can leave it open.

![QtCreator Application Development](../artwork/qtcreator-appdev-6.png "Application Development")

Click on *Finish* to finalize setting up the project. QtCreator opens the generated main file `ts-test/main.cpp` in its editor and automatically starts builing it with the kit. If everything is set up correctly, building will succeed. The program only initializes a Qt application context and then executes the Qt event loop. For test purposes we replace the code with:

```bash
#include <QCoreApplication>

int main(int argc, char *argv[])
{
    printf("Hello World\n");
    fflush(stdout);
}
```

If you click on the *run* button (button with the green triangle), QtCreator will deploy the application binary to the target and execute it. The *Application Output* tab shows the output of the application:

![QtCreator Application Development](../artwork/qtcreator-appdev-7.png "Application Development")

To debug the application click on the *debug* button (button with the green triangle with the bug symbol). QtCreator deploys the application binary to the target and executes it in the debugger. You can set breakpoints, analyse variables, step through the program etc:

![QtCreator Application Development](../artwork/qtcreator-appdev-9.png "Application Development")

#### Graphical Applications

Graphical applications require correct settings for the platform environment. To set the runtime environment for the remote target:

1. Click on *Projects* (the wrench icon) in the QtCreator toolbar on the left.
2. Under *Build & Run* click on *Run*.
3. In the *Environment* section click on *Fetch Device Environment*. QtCreator will read the environment for the user (as set when creating the device, commonly `root`) and display it in a table as pairs of *Variable* and *Value*.
4. Click on *Add* to add the following environment variables:

   Variable        | Value
   --------------- | --------------
   QT_QPA_PLATFORM | wayland-egl
   WAYLAND_DISPLAY | /run/wayland-0

5. Optionally you may check the box next to *Show in Application Output when running*. Setting this option shows the environment settings in the application output window before running the application which may help with debugging target issues.

![QtCreator Runtime Environment](../artwork/qtcreator-runtime-env.png "Runtime Environment")

#### Target Installation

QtCreator can install your application on the target. To enable target installation, edit the `<project>.pro` file and add

```bash
INSTALLS += target
```

By default the target installation path is `/opt/<project>/bin`. You can change that by setting:

```bash
target.path = /<path>/<to>/<executable>
```
