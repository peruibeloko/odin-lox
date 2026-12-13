package lox

import "core:fmt"

ValueType :: enum {
  Nil,
  Bool,
  Number,
}

Value :: struct {
  type: ValueType,
  as:   union {
    bool,
    f64,
  },
}

print_value :: proc(value: Value) {
  fmt.printf("%v", value)
}
