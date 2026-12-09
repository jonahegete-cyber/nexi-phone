# NEXWindows

NEXWindows is an iOS app project for running a **real Windows 10 or Windows 11 virtual machine locally on the iPhone**. The intended guest operating system runs on-device; the network is only needed to obtain the user's own Windows installation media and any optional updates.

## Current status

This repository contains the initial app scaffold and engineering plan. **It does not yet boot Windows.** The QEMU engine, display/input bridge, disk-image management, and device testing still need to be integrated.

## Important iOS constraints

- iOS does not expose Apple's Hypervisor.framework to ordinary iOS apps. x86-64 Windows therefore needs CPU emulation rather than hardware virtualization.
- QEMU's interpreter-only mode (the approach used by UTM SE) avoids JIT but is substantially slower than JIT-based emulation.
- iOS places strict memory and background-execution limits on apps. A Windows VM may be slow, may not fit in the available memory, and cannot be promised to run smoothly.
- Windows installation media and activation are the user's responsibility. NEXWindows will not bundle Windows ISO files or license keys.

## Planned milestones

1. **App shell** — choose Windows 10 or 11, import a user-provided ISO, show local storage and VM status.
2. **Engine integration** — evaluate and integrate a compatible, properly licensed QEMU build for iOS, including all required notices and source-code obligations.
3. **Local VM storage** — create and manage a virtual disk in the app's sandbox; keep VM data on-device.
4. **Display and input** — connect the emulated display, touch, keyboard, and pointer.
5. **Boot and test** — test installation and boot on real iPhone hardware, measure memory use and speed.
6. **Distribution** — investigate Apple's permitted app distribution routes and signing requirements.

## Build note

An iOS app target must be built and signed with Apple's supported toolchain. This source scaffold alone is not an installable IPA. Do not advertise a direct-install button until a legitimate distribution method and signed build are available.
