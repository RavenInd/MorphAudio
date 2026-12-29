// SPDX-License-Identifier: MIT
#include "morphaudio/producer.hpp"
#include <cassert>
#include <cstdio>
int main(){
 using namespace ma;
 for(auto rate:{44100u,48000u,96000u,192000u}){
  Shared s{};s.signature=magic;s.rate=rate;
  Mixer m;
  std::atomic<bool> done{false};
  std::vector<s16> clip(24000,16384);
  int result=-1;
  std::thread t([&]{result=publish(s,clip,[]{return true;});done=true;});
  size_t audible=0;
  while(!done){
   float out[128];for(auto&x:out)x=.25f;
   bool added;m.process(&s,out,out,128,1,false,added);
   for(float x:out){assert(x==.25f||x==.75f);if(x==.75f)++audible;}
   std::this_thread::sleep_for(std::chrono::microseconds(60));
  }
  t.join();assert(result==0);assert(audible==rate/2);assert(s.epoch==0);
  printf("PASS %u Hz: %zu frames, clip + microphone, ring drained\n",rate,audible);
 }
}
