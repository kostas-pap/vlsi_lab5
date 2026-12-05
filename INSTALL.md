# Installing the VLSI lab tools

Use a Linux shell. Run the commands for your distribution, then build OpenSTA from the extracted `vlsi_lab5` directory.

## Ubuntu and Ubuntu under WSL2

On Windows, run this command in PowerShell, then open the Ubuntu terminal. WSLg can open GTKWave in a desktop window. [Microsoft WSL installation](https://learn.microsoft.com/en-us/windows/wsl/install) · [Linux GUI apps on WSL](https://learn.microsoft.com/en-us/windows/wsl/tutorials/gui-apps)

```powershell
wsl --install -d Ubuntu-24.04
```

In Ubuntu, install the tools and OpenSTA build dependencies.

```bash
sudo apt-get update
sudo apt-get install -y iverilog gtkwave yosys graphviz python3 \
    git ca-certificates build-essential cmake bison flex libfl-dev swig \
    tcl-dev zlib1g-dev libeigen3-dev libfmt-dev autoconf automake libtool
```

## Fedora

```bash
sudo dnf install -y iverilog gtkwave yosys graphviz python3
```

## CentOS Stream 9 and 10

```bash
sudo dnf install -y dnf-plugins-core
sudo dnf config-manager --set-enabled crb
```

On Stream 9, run the following.

```bash
sudo dnf install -y epel-release epel-next-release
```

On Stream 10, run the following.

```bash
sudo dnf install -y epel-release
```

Then install the simulation and display tools.

```bash
sudo dnf install -y iverilog gtkwave graphviz python3 tar gzip
```

Download the Linux OSS CAD Suite archive for your CPU architecture and extract it into your home directory so that `$HOME/oss-cad-suite/bin/yosys` exists. [OSS CAD Suite releases](https://github.com/YosysHQ/oss-cad-suite-build/releases)

```bash
export PATH="$PATH:$HOME/oss-cad-suite/bin"
```

## OpenSTA

On Fedora or CentOS Stream, install the build dependencies.

```bash
sudo dnf install -y git ca-certificates make gcc gcc-c++ cmake bison flex swig \
    tcl-devel zlib-devel eigen3-devel fmt-devel autoconf automake libtool
```

On all distributions, run the following from the extracted `vlsi_lab5` directory.

```bash
bash setup/install_opensta.sh
export PATH="$PWD/tools/opensta/bin:$PATH"
```

Repeat the relevant `export` commands in each new lab shell.

## Verify the installation

```bash
command -v iverilog vvp gtkwave yosys dot sta python3
iverilog -V
yosys -V
yosys -Q -T -p 'help abc'
dot -V
sta -version
python3 --version
```
