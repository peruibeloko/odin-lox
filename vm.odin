package lox

import "core:fmt"

InterpretResult :: enum {
  Ok,
  CompileError,
  RuntimeError,
}

VM :: struct {
  chunk: Chunk,
  ip:    int,
  stack: [dynamic]Value,
}

vm: ^VM

initVM :: proc() {
  vm = new(VM)
}

freeVM :: proc() {
  free(vm)
}

interpret :: proc(source: string) -> InterpretResult {
  compile(source)
  return .Ok
}

push :: proc(value: Value) {
  append(&vm.stack, value)
}

pop :: proc() -> Value {
  result, ok := pop_safe(&vm.stack)
  return result
}

readOp :: proc() -> OpCode {
  return cast(OpCode)readByte()
}

readByte :: proc() -> u8 {
  inst := vm.chunk.code[vm.ip]
  vm.ip += 1
  return inst
}

readConst :: proc() -> Value {
  return vm.chunk.constants[readByte()]
}

run :: proc() -> InterpretResult {
  for {
    trace()
    switch instruction := readOp(); instruction {
    case .Return:
      printValue(pop())
      fmt.println()
      return .Ok
    case .Negate:
      push(-pop())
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
    case .Constant:
      push(readConst())
    }
  }
  return .Ok
}

trace :: proc() {
  fmt.printf("STACK          ")
  for i := 0; i < len(vm.stack); i += 1 {
    fmt.printf("[ ")
    printValue(vm.stack[i])
    fmt.printf(" ]")
  }
  fmt.println("\n")
  disassembleInstruction(vm.chunk, vm.ip)
}
