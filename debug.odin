package main

import "core:fmt"

disassembleChunk :: proc(chunk: Chunk, name: string) {
  fmt.printfln("== %v ==", name);

  for offset := 0; offset < len(chunk.code); {
    offset = disassembleInstruction(chunk, offset);
  }
}

disassembleInstruction :: proc (chunk: Chunk, offset: int) -> int {
  fmt.printf("%04d ", offset);

  instruction := chunk.code[offset];
  
  switch cast(OpCode) instruction {
    case .Return:
      return simpleInstruction("OP_RETURN", offset);
    case:
      fmt.printfln("Unknown code %d", instruction);
      return offset + 1
  }
}

simpleInstruction :: proc (name: string, offset: int) -> int {
  fmt.println(name);
  return offset + 1;
}