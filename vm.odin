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
  fmt.eprintfln(format, args)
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

add :: proc(a: f64, b: f64) -> f64 { return a + b }
sub :: proc(a: f64, b: f64) -> f64 { return a - b }
mul :: proc(a: f64, b: f64) -> f64 { return a * b }
div :: proc(a: f64, b: f64) -> f64 { return a / b }

binary_op :: proc(op: proc(_: f64, _: f64) -> f64) -> bool {
  b_f64, b_ok := pop().as.(f64)
  a_f64, a_ok := pop().as.(f64)

  if !a_ok || !b_ok {
    runtimeError("Operands must be numbers.")
    return false
  }

  push({type = .Number, as = op(a_f64, b_f64)})
  return true
}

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
    switch instruction := read_op(); instruction {
      case .Return:
        print_value(pop())
        fmt.println()
        return .Ok

      case .Negate:
        value, ok := pop().as.(f64)
        if !ok {
          runtimeError("Operand must be a number.")
          return .Runtime_Error
        }
        push({type = .Number, as = -value})

      case .Add: if !binary_op(add) { return .Runtime_Error }
      case .Subtract: if !binary_op(sub) { return .Runtime_Error }
      case .Multiply: if !binary_op(mul) { return .Runtime_Error }
      case .Divide: if !binary_op(div) { return .Runtime_Error }

      case .Constant: push(read_const())
      case .Nil: push({type = .Nil, as = 0})
      case .True: push({type = .Bool, as = true})
      case .False: push({type = .Bool, as = false})

      case: fmt.eprintfln("unknown opcode: %v", instruction)
    }
  }
  return .Ok
}
