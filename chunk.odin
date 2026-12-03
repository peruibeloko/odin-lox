package main

OpCode :: enum u8 {
  Return,
  Constant,
}

Chunk :: struct {
  code:      [dynamic]u8,
  lines:     [dynamic]int,
  constants: [dynamic]Value,
}

addConstant :: proc(chunk: ^Chunk, value: Value) -> int {
  append(&chunk.constants, value)
  return len(&chunk.constants) - 1
}

writeOp :: proc(chunk: ^Chunk, op: OpCode, line: int) {
  append(&chunk.code, u8(op))
  append(&chunk.lines, line)
}

writeByte :: proc(chunk: ^Chunk, byte: u8, line: int) {
  append(&chunk.code, byte)
  append(&chunk.lines, line)
}

freeChunk :: proc(chunk: ^Chunk) {
  delete(chunk.code)
  delete(chunk.lines)
  delete(chunk.constants)
}
