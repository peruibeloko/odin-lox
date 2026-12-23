package lox

import "core:fmt"

ValueType :: enum {
  Nil,
  Bool,
  Number,
}

ValueData :: union {
  bool,
  f64,
}

Value :: struct {
  type: ValueType,
  as:   ValueData,
}

print_value :: proc(value: Value) {
  switch value.type {
    case .Bool, .Number: fmt.printf("%v", value.as)
    case .Nil: fmt.print("nil")
  }
}

values_equal :: proc(a: Value, b: Value) -> bool {
  if a.type != b.type { return false }

  switch a.type {
    case .Nil: return true
    case .Bool: return a.as.(bool) == b.as.(bool)
    case .Number: return a.as.(f64) == b.as.(f64)
    case: unreachable()
  }
}
