package lox

import "core:fmt"

disassemble_chunk :: proc(chunk: Chunk, name: string) {
  fmt.printfln("== %v ==", name)

  for offset := 0; offset < len(chunk.code); {
    offset = disassemble_instruction(chunk, offset)
  }
}

disassemble_instruction :: proc(chunk: Chunk, offset: int) -> int {
  fmt.printf("%04d ", offset)

  if offset > 0 && chunk.lines[offset] == chunk.lines[offset - 1] {
    fmt.printf("   | ")
  } else {
    fmt.printf("%4d ", chunk.lines[offset])
  }

  instruction := chunk.code[offset]

  switch Op_Code(instruction) {
    case .Return: return simple_instruction("OP_RETURN", offset)

    case .Negate: return simple_instruction("OP_NEGATE", offset)
    case .Not: return simple_instruction("OP_NOT", offset)

    case .Add: return simple_instruction("OP_ADD", offset)
    case .Subtract: return simple_instruction("OP_SUBTRACT", offset)
    case .Multiply: return simple_instruction("OP_MULTIPLY", offset)
    case .Divide: return simple_instruction("OP_DIVIDE", offset)

    case .Equal: return simple_instruction("OP_EQUAL", offset)
    case .Greater: return simple_instruction("OP_GREATER", offset)
    case .Less: return simple_instruction("OP_LESS", offset)

    case .Constant: return constant_instruction("OP_CONSTANT", chunk, offset)
    case .Nil: return simple_instruction("OP_NIL", offset)
    case .True: return simple_instruction("OP_TRUE", offset)
    case .False: return simple_instruction("OP_FALSE", offset)

    case:
      fmt.printfln("Unknown code %d", instruction)
      return offset + 1
  }
}

constant_instruction :: proc(name: string, chunk: Chunk, offset: int) -> int {
  const_index := chunk.code[offset + 1]
  fmt.printf("%-16s %4d '", name, const_index)
  print_value(chunk.constants[const_index])
  fmt.println("'")
  return offset + 2
}

simple_instruction :: proc(name: string, offset: int) -> int {
  fmt.println(name)
  return offset + 1
}
