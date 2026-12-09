# NEXWindows — technical plan

## Chosen direction

- Native interface: SwiftUI.
- Guest CPU: x86-64 emulation for conventional Windows 10/11 ISO media.
- Candidate engine: QEMU, subject to a reviewed iOS-compatible build and license compliance.
- Execution mode: interpreter-only baseline for ordinary iOS distribution; do not assume JIT or Hypervisor.framework access.
- VM files: app-local Application Support storage; no cloud dependency at runtime.
- Guest disk: user-created virtual disk image; Windows ISO selected by the user through the iOS document picker.

## First supported configuration (target, not a promise)

- One VM at a time.
- x86-64 guest machine.
- User-supplied Windows ISO.
- Local virtual disk.
- Basic emulated display, keyboard, and pointer.
- Offline boot after installation.

## Engineering gates

Before enabling “Start Windows”:
1. QEMU must be compiled for the supported iOS target.
2. The exact build must comply with QEMU and all bundled dependency licenses.
3. The app must be able to allocate guest memory within iOS limits.
4. The display and input bridge must work without private APIs.
5. A real device test must complete a guest boot.

Windows 11's requirements (including firmware, Secure Boot, TPM, and memory/storage requirements) need separate compatibility work. Windows 10 may be easier to test first, but it is still x86-64 emulation and may be very slow.

## Not in scope

- Downloading Windows from unofficial sources.
- Bundling Windows installation media or activation keys.
- Bypassing iOS signing, JIT, or platform security controls.
- Claiming the VM works before it has been built and tested on hardware.
