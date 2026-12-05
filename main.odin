package main

main :: proc() {
  chunk := Chunk{}

  constant := addConstant(&chunk, 1.2)
  writeChunk(&chunk, .Constant, 123)
  writeChunk(&chunk, constant, 123)

  writeChunk(&chunk, .Return, 123)

  disassembleChunk(chunk, "test chunk")
  freeChunk(&chunk)
}
