package main

OpCode :: enum u8 {
  Return
};

Chunk :: struct {
  code: [dynamic]u8
}

writeOp :: proc(chunk: ^Chunk, op: OpCode) {
  append(&chunk.code, u8(op));
}

writeChunk :: proc(chunk: ^Chunk, byte: u8) {
  append(&chunk.code, byte);
}

freeChunk :: proc(chunk: ^Chunk) {
  delete(chunk.code);
}