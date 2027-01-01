#pragma once

// Copyright (c) 2018-present The Alive2 Authors.
// Distributed under the MIT license that can be found in the LICENSE file.

#include <cstdint>
#include <string>

namespace smt {

struct smt_initializer {
  smt_initializer();
  ~smt_initializer();
  void reset();

private:
  void init();
  void destroy();
};


void set_query_timeout(std::string ms);
const char* get_query_timeout();
void set_random_seed(std::string seed);
const char *get_random_seed();

void set_memory_limit(uint64_t limit);
// returns true if the memory usage is at least limit / divisor
bool hit_memory_limit(unsigned divisor = 1);

void start_logging(const char *path = "z3_log.txt");

}
