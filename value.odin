package lox

import "core:fmt"

Value :: f64

printValue :: proc(value: Value) {
  fmt.printf("%g", value)
}
