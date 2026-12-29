# Windows validation

## Preview scope

This release provides an in-process demonstration and uninstalled binaries. No virtual cable, external soundboard, driver registration, trust-store edits or reboot are needed to run offline tests. Delete the extracted directory to uninstall. The optional build tools write only to the working tree.

The capture and extension INX files describe a lab profile for one HyperX QuadCast S USB hardware revision (03F0 / 0294, 4101, MI_00). The topology reference, microphone association and unused endpoint effect slot are assumptions for this profile. A hardware ID match alone cannot establish them. There is no OEM affiliation. The directory does not include WDK headers or binaries.

## Reproducible checks

1. Run `tools\build.cmd` from an x64 Native Tools shell. Run `powershell -NoProfile -File tools\package.ps1 -CheckWdk` on a fresh tree with InfVerif and Inf2Cat on PATH. This creates UTF-16LE INF inputs and performs validation without generating signed catalogs.
2. The preflight uses the WDK target `10_25H2_X64`. This identifier checks package syntax for a target. Compatibility with Windows 11 26H2 and a real capture graph is unverified.
3. For a future signed build, verify the approved DLL, regenerate the catalogs from the exact final files, sign the catalogs separately, then verify both file membership and publisher trust on a clean machine. The INF requests PETrust. An Authenticode signature alone does not grant that additional trust level.

## Requirements before a live release

An installer must check for an existing endpoint effect, show changes in advance and obtain informed consent. Never replace an occupied effect slot. Keep the physical microphone and default output unchanged. Record only the state needed for rollback. Require an explicit endpoint and user authorization. Refuse unknown ownership. On a dedicated test system verify the clip in an independent recording alongside live speech. Check simultaneous capture, USB removal, mute, revocation, crash recovery and uninstall. Verify that removal restores the original effect and device selection. Keep standard Windows security protections enabled.

A release that installs the effect is blocked until these checks pass. The preview deliberately includes no system installer.

Microsoft references · [APO integration](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/implementing-audio-processing-objects) · [Signature attributes](https://learn.microsoft.com/en-us/windows-hardware/drivers/install/inf-signatureattributes-section)
