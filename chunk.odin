package lox

OpCode :: enum u8 {
  Return,
  Negate,
  Add,
  Subtract,
  Multiply,
  Divide,
  Constant,
}

Chunk :: struct {
  code:      [dynamic]u8,
  lines:     [dynamic]int,
  constants: [dynamic]Value,
}

addConstant :: proc(chunk: ^Chunk, value: Value) -> u8 {
  append(&chunk.constants, value)
  return cast(u8)len(&chunk.constants) - 1
}

writeOp :: proc(chunk: ^Chunk, op: OpCode, line: int) {
  append(&chunk.code, u8(op))
  append(&chunk.lines, line)
}

writeByte :: proc(chunk: ^Chunk, byte: u8, line: int) {
  append(&chunk.code, byte)
  append(&chunk.lines, line)
}

writeChunk :: proc {
  writeOp,
  writeByte,
}

freeChunk :: proc(chunk: ^Chunk) {
  delete(chunk.code)
  delete(chunk.lines)
  delete(chunk.constants)
}
