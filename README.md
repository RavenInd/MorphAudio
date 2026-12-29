# MorphAudio

**Experimental Windows capture APO and C++17 mixer** · [MIT](LICENSE) · Windows 11 x64

MorphAudio adds short mono PCM clips to a physical microphone stream. Developers can test the mix in memory, integrate the sender with their own software, or inspect an experimental Windows endpoint effect. The project runs locally and creates no virtual audio device. It has no account, paid feature or game dependency.

> **Developer preview 0.1.0** · Unsigned. The offline demo is ready to try. Live capture on a physical device is unverified. The preview does not install a driver or change Windows audio settings. Do not install the experimental INF templates on a daily-use system.

## Try the mixer

With GCC or Clang on Linux or macOS, run from the repository root

```sh
c++ -std=c++17 -Iinclude examples/offline.cpp -o demo
./demo
bash tools/test.sh
```

The demo adds half scale to the first stereo frame, then passes the second frame unchanged. Expected output

```text
mixed stereo 0.750 0.250 | dry stereo 0.125 0.375
```

## Build on Windows

Use an x64 Native Tools Command Prompt with the MSVC C++ toolchain and Windows 11 SDK installed. A clean build requires no administrative rights.

```bat
tools\build.cmd
powershell -NoProfile -File tools\package.ps1
```

The build runs the mixer tests, a synthetic effect pipeline and a 100-cycle COM test of the DLL. The packaging script verifies file metadata and stages a developer ZIP in `build/`. The optional `-CheckWdk` switch needs WDK tools on PATH. [Windows packaging notes](docs/windows.md).

## Downloads and verification

See [releases](https://github.com/RavenInd/MorphAudio/releases) and [builds](https://github.com/RavenInd/MorphAudio/actions). The Windows developer preview contains two binaries, documentation, the license and packaging templates. Compare the ZIP SHA-256 with its release checksum. This only checks for a mismatch. It does not establish publisher trust.

Run `MorphAudioSend.exe --offline-test` from the extracted directory. A zero process exit code means all offline checks passed. The sender has no graphical window. To remove the preview, delete its extracted directory. There is no background service to uninstall.

## Integration

| Component | Responsibility |
| --- | --- |
| [Mixer](include/morphaudio/mixer.hpp) | Bounded ring buffer and float32 mixing in the capture callback |
| [Producer](include/morphaudio/producer.hpp) | Resampling, flow control and cancellation outside the audio engine |
| [Windows APO](src/apo.cpp) | COM lifecycle, format negotiation and capture endpoint identity |
| [Sender](src/send.cpp) | Read a PCM pipe and check active capture sessions |
| [Interface guide](docs/interface.md) | Session rules, limits and return codes |

**Privacy boundary.** Windows endpoint effects may affect every application recording that microphone. The sender checks session ownership, but session changes can race playback. Do not use this preview for sensitive calls. See [privacy](PRIVACY.md) and [security](SECURITY.md).

## Code signing policy

[Code signing policy](docs/signing.md) · [Privacy policy](PRIVACY.md) · [Contributing](CONTRIBUTING.md)

We intend to apply to SignPath Foundation for free code signing of the standalone open-source component. Approval is pending our application. The preview is unsigned. No proprietary client or installer is included in this project. An independent closed-source client maintained by the same author may consume the public release, initially for free and later with an optional premium subscription. This does not change the MIT license of MorphAudio.
