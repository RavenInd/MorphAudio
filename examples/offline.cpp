// SPDX-License-Identifier: MIT
// Mix a synthetic stereo signal and a one-frame clip without Windows or a microphone.
#include <morphaudio/mixer.hpp>
#include <cstdio>
int main() {
    ma::Shared queue{};
    ma::Mixer mixer{};
    float input[] = {0.25f,-0.25f,0.125f,0.375f};
    float output[4]{};
    bool added = false;

    // The example is single threaded. For real senders use ma::publish().
    queue.epoch = 1;
    queue.data[0] = 16384; // half scale
    queue.written = 1;
    mixer.process(&queue, input, output, 2, 2, false, added);
    std::printf("mixed stereo %.3f %.3f | dry stereo %.3f %.3f\n",
                output[0], output[1], output[2], output[3]);
    return added && output[0] == 0.75f && output[1] == 0.25f &&
           output[2] == input[2] && output[3] == input[3] ? 0 : 1;
}
