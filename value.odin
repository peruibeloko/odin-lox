package main

import "core:fmt"
Value :: union {
  f64
}

printValue :: proc(value: Value) {
  fmt.printf("%g", value)
}
