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

interpret :: proc(source: string) -> Interpret_Result {
  chunk := new(Chunk)
  defer free_chunk(chunk)

  if !compile(source, chunk) { return .Compile_Error }

  vm.chunk = chunk^
  vm.ip = 1

  return run()
}

push :: proc(value: Value) {
  append(&vm.stack, value)
}

pop :: proc() -> Value {
  result, ok := pop_safe(&vm.stack)
  return result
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

run :: proc() -> Interpret_Result {
  for {
    trace()
    switch instruction := read_op(); instruction {
      case .Return:
        print_value(pop())
        fmt.println()
        return .Ok
      case .Negate: push(-pop())
      case .Add:
        b := pop()
        a := pop()
        push(a + b)
      case .Subtract:
        b := pop()
        a := pop()
        push(a - b)
      case .Multiply:
        b := pop()
        a := pop()
        push(a * b)
      case .Divide:
        b := pop()
        a := pop()
        push(a / b)
      case .Constant: push(read_const())
    }
  }
  return .Ok
}

trace :: proc() {
  fmt.printf("STACK          ")
  for i := 0; i < len(vm.stack); i += 1 {
    fmt.printf("[ ")
    print_value(vm.stack[i])
    fmt.printf(" ]")
  }
  fmt.println("\n")
  disassemble_instruction(vm.chunk, vm.ip)
}
