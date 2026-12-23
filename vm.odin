package lox

import "core:fmt"

Interpret_Result :: enum {
  Ok,
  Compile_Error,
  Runtime_Error,
}

VM :: struct {
  chunk: Chunk,
  ip:    int,
  stack: [dynamic]Value,
}

vm: ^VM

init_vm :: proc() {
  vm = new(VM)
}

free_vm :: proc() {
  free(vm)
}

runtimeError :: proc(format: string, args: ..any) {
  if len(args) == 0 {
    fmt.eprintfln(format)
  } else {
    fmt.eprintfln(format, args)
  }
  fmt.eprintfln("[line %v] in script", vm.chunk.lines[vm.ip])
}

push :: proc(value: Value) {
  append(&vm.stack, value)
}

pop :: proc() -> Value {
  result, ok := pop_safe(&vm.stack)
  return result
}

peek :: proc(distance: int) -> Value {
  return vm.stack[len(vm.stack) - 1 - distance]
}

read_op :: proc() -> Op_Code {
  return Op_Code(read_byte())
}

read_byte :: proc() -> byte {
  inst := vm.chunk.code[vm.ip]
  vm.ip += 1
  return inst
}

read_const :: proc() -> Value {
  return vm.chunk.constants[read_byte()]
}

add :: proc(a: f64, b: f64) -> ValueData { return a + b }
sub :: proc(a: f64, b: f64) -> ValueData { return a - b }
mul :: proc(a: f64, b: f64) -> ValueData { return a * b }
div :: proc(a: f64, b: f64) -> ValueData { return a / b }

gt :: proc(a: f64, b: f64) -> ValueData { return a > b }
lt :: proc(a: f64, b: f64) -> ValueData { return a < b }

binary_op :: proc(
  out_type: ValueType,
  op: proc(_: f64, _: f64) -> ValueData,
) -> bool {
  b_f64, b_ok := pop().as.(f64)
  a_f64, a_ok := pop().as.(f64)

  if !a_ok || !b_ok {
    runtimeError("Operands must be numbers.")
    return false
  }

  push({type = out_type, as = op(a_f64, b_f64)})
  return true
}

negate :: proc() -> bool {
  value, ok := pop().as.(f64)
  if !ok {
    runtimeError("Operand must be a number.")
    return false
  }
  push({type = .Number, as = -value})
  return true
}

is_falsey :: proc(value: Value) -> bool {
  return value.type == .Nil || value.type == .Bool && !value.as.(bool)
}

not :: proc() {
  push({type = .Bool, as = is_falsey(pop())})
}

equal :: proc() {
  a := pop()
  b := pop()
  push({type = .Bool, as = values_equal(a, b)})
}

dispatch_return :: proc() {
  print_value(pop())
  fmt.println()
}

// ? Dispatching

interpret :: proc(source: string) -> Interpret_Result {
  chunk := new(Chunk)
  defer free_chunk(chunk)

  if !compile(source, chunk) { return .Compile_Error }

  vm.chunk = chunk^
  vm.ip = 0

  return run()
}

run :: proc() -> Interpret_Result {
  for {
    ok := true

    switch instruction := read_op(); instruction {
      case .Return: { dispatch_return(); return .Ok }

      case .Negate: ok = negate()
      case .Not: not()

      case .Add: ok = binary_op(.Number, add)
      case .Subtract: ok = binary_op(.Number, sub)
      case .Multiply: ok = binary_op(.Number, mul)
      case .Divide: ok = binary_op(.Number, div)

      case .Equal: equal()
      case .Greater: ok = binary_op(.Bool, gt)
      case .Less: ok = binary_op(.Bool, lt)

      case .Constant: push(read_const())
      case .Nil: push({type = .Nil, as = 0})
      case .True: push({type = .Bool, as = true})
      case .False: push({type = .Bool, as = false})

      case: fmt.eprintfln("unknown opcode: %v", instruction)
    }

    if !ok { return .Runtime_Error }
  }
  return .Ok
}
