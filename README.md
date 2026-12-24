[![Build firmware](https://github.com/jaz119/mist-firmware/actions/workflows/test-build.yaml/badge.svg)](https://github.com/jaz119/mist-firmware/actions/workflows/test-build.yaml)

**MiST** and **SiDi128** firmware fork
=========================

The purpose of this fork is to clean up outdated code and further improve it.

*Changelog*:
- Improved USB support:
    - Improved Hub event handling for better peripheral compatibility
    - MAX3421e INT pin is used to wait for interrupts instead of polling the SPI bus
    - HID: better compatibility for modern devices in *Report mode*
    - Network: New *USB CDC-ECM* driver

- Smaller size, but speed optimized:
    - Faster loading of FPGA cores
    - Reduced RAM consumption, firmware size:

        | text   | data | bss   | dec    | hex   | filename     |
        | :--    | :--  | :--   | :--    | :--   | :--          |
        | 154864 | 0    | 44848 | 199712 | 30c20 | firmware.elf |

- Other:
    - FatFs updated to version 0.16
    - 8BIT: indexing used for faster ROM loading
    - Disk images and ROMs can be loaded from any directory
    - Obsolete *ASIX* and *PL2303* drivers are **disabled** by default
    - LFN is now limited to 80 chars
    - SD card hot-swap

- *Minimig core*:
    - X-Surf compatible 10-Mbit Ethernet support
    - Removed legacy V1 core support

- *MiSTery core*:
    - Redesigned menu structure (Minimig-style)
    - ACSI: full ICD/SCSI-2 support with hot-swappable images and Read-Only mode
    - Better network support (EtherNEC/NetUSBee)
    - Removed legacy ST core support
    - Removed direct SD card mode

Binaries can be found in [Latest Build](https://github.com/jaz119/mist-firmware/releases/tag/latest-build).
