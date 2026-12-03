package main

import "core:fmt"

main :: proc() {
  chunk := Chunk{}

  constant := addConstant(&chunk, 1.2)
  writeOp(&chunk, .Constant, 123)
  writeByte(&chunk, cast(u8)constant, 123)

  writeOp(&chunk, .Return, 123)

  disassembleChunk(chunk, "test chunk")
  freeChunk(&chunk)
}
