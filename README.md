# Tiny Calculator OS

A tiny x86 BIOS boot sector written in NASM. It boots directly into a text-based calculator, with no underlying operating system required.

> **Run it in an emulator.** This project targets legacy BIOS boot and is not a UEFI application or a complete general-purpose OS. Use QEMU for testing; do not write the image to a disk you care about.

## Features

- Add, subtract, multiply, and divide
- Accepts unsigned decimal inputs from `0` to `65535`
- Prints negative subtraction results
- Uses integer division, so any remainder is discarded
- Runs as a 512-byte BIOS boot sector

## Requirements

- [NASM](https://www.nasm.us/) assembler
- [QEMU](https://www.qemu.org/) x86 system emulator
- Both `nasm` and `qemu-system-i386` available on your `PATH`

## Build

Open PowerShell in the repository folder and run:

```powershell
.\build.ps1
```

The boot image is written to `build\calculator.img`. The build script checks that it is exactly 512 bytes and has the BIOS boot signature.

## Run

```powershell
.\run.ps1
```

Enter the first number, an operator (`+`, `-`, `*`, or `/`), and the second number. The calculator then prompts for another calculation.

## How it works

The BIOS loads the boot sector at `0x7C00`. The boot code initializes the real-mode stack, reads keystrokes through BIOS services, performs the arithmetic, and prints the result using BIOS text output. The last two bytes contain the boot signature `55 AA`.

## Project files

| File | Purpose |
| --- | --- |
| `boot.asm` | 16-bit x86 boot sector and calculator logic |
| `build.ps1` | Builds and validates the raw boot image |
| `run.ps1` | Starts the image in QEMU |
