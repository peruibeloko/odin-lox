package lox

import "core:fmt"

disassembleChunk :: proc(chunk: Chunk, name: string) {
  fmt.printfln("== %v ==", name)

  for offset := 0; offset < len(chunk.code); {
    offset = disassembleInstruction(chunk, offset)
  }
}

disassembleInstruction :: proc(chunk: Chunk, offset: int) -> int {
  fmt.printf("%04d ", offset)

  if offset > 0 && chunk.lines[offset] == chunk.lines[offset - 1] {
    fmt.printf("   | ")
  } else {
    fmt.printf("%4d ", chunk.lines[offset])
  }

  instruction := chunk.code[offset]

  switch cast(OpCode)instruction {
  case .Return:
    return simpleInstruction("OP_RETURN", offset)
  case .Negate:
    return simpleInstruction("OP_NEGATE", offset)
  case .Add:
    return simpleInstruction("OP_ADD", offset)
  case .Subtract:
    return simpleInstruction("OP_SUBTRACT", offset)
  case .Multiply:
    return simpleInstruction("OP_MULTIPLY", offset)
  case .Divide:
    return simpleInstruction("OP_DIVIDE", offset)
  case .Constant:
    return constantInstruction("OP_CONSTANT", chunk, offset)
  case:
    fmt.printfln("Unknown code %d", instruction)
    return offset + 1
  }
}

constantInstruction :: proc(name: string, chunk: Chunk, offset: int) -> int {
  constIndex := chunk.code[offset + 1]
  fmt.printf("%-16s %4d '", name, constIndex)
  printValue(chunk.constants[constIndex])
  fmt.println("'")
  return offset + 2
}

simpleInstruction :: proc(name: string, offset: int) -> int {
  fmt.println(name)
  return offset + 1
}
