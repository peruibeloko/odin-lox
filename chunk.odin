package lox

Op_Code :: enum byte {
  Return,
  Negate,
  Add,
  Subtract,
  Multiply,
  Divide,
  Constant,
}

Chunk :: struct {
  code:      [dynamic]byte,
  lines:     [dynamic]int,
  constants: [dynamic]Value,
}

add_constant :: proc(chunk: ^Chunk, value: Value) -> byte {
  append(&chunk.constants, value)
  return byte(len(&chunk.constants) - 1)
}

write_op :: proc(chunk: ^Chunk, op: Op_Code, line: int) {
  append(&chunk.code, byte(op))
  append(&chunk.lines, line)
}

write_byte :: proc(chunk: ^Chunk, byte: byte, line: int) {
  append(&chunk.code, byte)
  append(&chunk.lines, line)
}

write_chunk :: proc {
  write_op,
  write_byte,
}

free_chunk :: proc(chunk: ^Chunk) {
  delete(chunk.code)
  delete(chunk.lines)
  delete(chunk.constants)
}
