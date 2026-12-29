// SPDX-License-Identifier: MIT
#include "../src/exclusive.hpp"
#include <cassert>
#include <cstdio>
int main(){
 ma::Owners a{42};assert(!a.allowed());
 a.active(42,true);assert(a.allowed());
 a.active(42,true);assert(a.allowed());
 a.active(53,true);assert(!a.allowed());
 a.active(42,true);assert(!a.allowed());
 ma::Owners b{42};b.active(42,false);b.active(42,true);assert(!b.allowed());
 ma::Owners c{0};c.active(0,true);assert(!c.allowed());
 std::puts("Capture guard: absent, exclusive, concurrent, shared, invalid PID OK");
}
