# NEXWindows engine integration

## Decision

Use the upstream UTM iOS codebase as the QEMU/TCG engine and display/input implementation. Do not copy isolated QEMU files into this small app: UTM contains the iOS VM lifecycle, SPICE display, input handling, disk management, helper extension, QEMU fork, and dependency build scripts.

Upstream:
- Source: https://github.com/utmapp/UTM
- iOS build guide: https://github.com/utmapp/UTM/blob/main/Documentation/iOSDevelopment.md
- License: Apache-2.0 for UTM itself; QEMU and bundled dependencies include additional licenses that must be preserved and reviewed.

## What this means for NEXWindows

The current SwiftUI files in `iOS/` are a product concept/prototype only. They are not yet connected to QEMU and must not be presented as a working VM. The production implementation should use UTM's actual VM models and display controller rather than a second homemade emulator wrapper.

## Required build environment

A Mac with a current Xcode is required for the native iOS build. UTM's own build guide uses a recursive clone, its iOS-SE dependency sysroot (`ios-tci-arm64`), and the upstream build scripts. A GitHub-hosted macOS runner can potentially automate this, but it still needs the required Xcode toolchain and dependency artifacts.

Upstream build outline (follow the current upstream guide because flags and dependencies can change):

```sh
git clone --recursive https://github.com/utmapp/UTM.git
# Download and extract the matching ios-tci-arm64 Sysroot artifact
# into the UTM repository root.
./scripts/build_utm.sh -k iphoneos -s iOS-SE -a arm64 -o build
```

This produces an unsigned archive, not an installable app. Signing and provisioning are separate steps. The upstream project documents its own packaging requirements.

## Integration milestones

1. Pin an upstream UTM release/commit and fetch all recursive submodules.
2. Build the iOS-SE target and verify its architecture and embedded frameworks.
3. Rebrand the app bundle/display name and replace the initial app entry UI with the NEXWindows Windows-version picker.
4. Configure an x86_64 PC machine profile, local virtual disk, and user-selected Windows ISO.
5. Connect the picker to UTM's real VM configuration and lifecycle APIs.
6. Test Windows 10 first on a physical iPhone; measure launch time, memory pressure, and usability.
7. Add Windows 11 only after checking its firmware/TPM/Secure Boot requirements and actual device performance.
8. Preserve all upstream and dependency license notices in the distributed app.

## Device and performance constraints

- iOS does not provide Hypervisor.framework to ordinary iOS apps. x86_64 Windows must be CPU-emulated on an iPhone.
- UTM SE uses its threaded interpreter and does not require JIT, but is substantially slower than JIT-enabled UTM.
- iOS limits the memory an app can allocate. A Windows VM may be too slow or exceed the available memory; success on this iPhone is not guaranteed.
- The guest can run offline after the ISO and virtual disk are stored locally. Internet is not needed for the emulation itself.
- Windows installation media and activation are not included. The user supplies their own legitimate installation media and license.

## Current status

The NEXWindows shell and this integration plan are committed. The QEMU engine has **not** yet been imported, built, signed, or tested. There is no working IPA at this stage.
