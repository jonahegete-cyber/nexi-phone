# NEXWindows

NEXWindows is an iOS app project intended to run a real Windows 10 or Windows 11 virtual machine locally on an iPhone. The guest OS is intended to execute on-device, not in a browser or on a remote server.

## Current implementation

- SwiftUI app shell with Windows 10 / Windows 11 selection.
- User-selected ISO import.
- ISO copied into the app's private Application Support directory so it is available locally after import.
- Preliminary VM configuration presets.
- Explicit engine status: Windows boot is disabled until a real emulator is integrated.

**This is still a development build, not a working Windows emulator.** The QEMU engine, virtual disk creation, VM lifecycle, display/input bridge, signing, and physical-device tests remain outstanding.

## Engine direction

The planned engine is upstream [UTM](https://github.com/utmapp/UTM), which uses QEMU. UTM SE supports x86_64 emulation without JIT but is significantly slower than JIT-enabled UTM. iOS does not expose Hypervisor.framework to ordinary iOS apps, so x86-64 Windows must be emulated on the iPhone CPU.

Official build instructions: [UTM iOS Development](https://github.com/utmapp/UTM/blob/main/Documentation/iOSDevelopment.md).

## Device constraints

- Windows x86-64 is CPU-emulated; performance may be very slow.
- iOS memory limits may prevent a full Windows VM from running reliably.
- Windows 11 firmware, TPM, Secure Boot, storage, and memory requirements need separate compatibility work and device testing.
- Once the ISO and VM disk are stored locally, the guest can operate offline.
- The user must supply legitimate Windows installation media and activation.

## Build and distribution

A native iOS app must be built with Xcode and signed using an Apple-supported signing method. A GitHub source repository is not itself an installable app. No IPA is produced by this source-only scaffold yet.
