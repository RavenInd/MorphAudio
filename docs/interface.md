# Interface v1

## Offline C++ API

The host owns a `ma::Mixer` for the lifetime of a stream. Use the sample in [examples/offline.cpp](../examples/offline.cpp) for a two-frame example. The callback accepts interleaved float32 input and output of equal size, a frame count and 1–32 channels. In-place buffers are supported. A silent input can have a null sample pointer. A null queue passes dry audio through. The mixer limits summed samples to ±1 and leaves unaffected samples alone.

For live producers use `ma::publish(queue, samples, alive)` with one producer and one consumer. Samples are signed 16-bit mono at 48 kHz, from one sample to 480,000 samples inclusive. The producer linearly resamples for the current endpoint. The sender does no decoding. Decode compressed files before sending. Do not call publish on an audio thread.

The queue holds 16,384 samples. An epoch reset and an acknowledgement separate consecutive clips. Cursor differences greater than capacity suppress mixing. The producer limits queued time, checks liveness and times out when progress stalls. A success means the mixer consumed the clip. A remote listener can still hear a shorter clip due to gating, downstream latency or transport loss.

## Windows helper

- `MorphAudioSend.exe --offline-test` exercises the adjacent DLL without opening a mic.
- `MorphAudioSend.exe --probe PID` prints active capture endpoint IDs for the specified process, one per line. An empty list is valid. It reads session metadata.
- `MorphAudioSend.exe "{endpoint-guid}" PID` accepts a binary pipe on standard input. Supply raw little-endian PCM without a WAV header. Close the pipe after the last byte. The sender validates the complete clip before publishing. This path requires a separately provisioned test device.

| Exit | Meaning |
| --- | --- |
| 0 | Operation succeeded |
| 2 | Invalid arguments or input, or COM failure |
| 3 | Missing mapping or unsupported queue, rate or format |
| 4 | Queue handshake or drain stalled |
| 5 | Producer lost authorization or the connection changed |
| 6 | Active capture owner could not be uniquely confirmed |
| 7 | Another writer holds the queue or its lock cannot be opened |

Offline-test exit codes are independent. Codes 1–10 identify COM or sample validation failures and 11–13 indicate location, load or export errors.

## Isolation limits

The capture identity must match the endpoint metadata. Discovery and render paths cannot authorize mixing. The effect checks a per-endpoint local authorization policy and permits access to the selected Windows account. A mapping contains clip data and state, never microphone samples. Other processes running as that same account are inside the trust boundary. The helper checks active recording sessions before playback and approximately every 75 ms. This is a best-effort check. Windows does not isolate an endpoint effect to one process. Already-buffered samples can still be captured when a second application starts recording.
