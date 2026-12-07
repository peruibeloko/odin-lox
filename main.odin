package lox

import "core:fmt"
main :: proc() {
  initVM()
  chunk := Chunk{}

  writeChunk(&chunk, .Constant, 10)
  writeChunk(&chunk, addConstant(&chunk, 1.2), 10)

  writeChunk(&chunk, .Constant, 10)
  writeChunk(&chunk, addConstant(&chunk, 3.4), 10)

  writeChunk(&chunk, .Add, 10)

  writeChunk(&chunk, .Constant, 11)
  writeChunk(&chunk, addConstant(&chunk, 5.6), 11)

  writeChunk(&chunk, .Divide, 11)

  writeChunk(&chunk, .Return, 12)

  disassembleChunk(chunk, "test chunk")
  fmt.println("-----")

  interpret(chunk)

  freeVM()
  freeChunk(&chunk)
}
