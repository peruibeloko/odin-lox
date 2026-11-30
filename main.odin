package main

import "core:fmt"

main :: proc() {
	chunk := Chunk{};
  writeOp(&chunk, .Return);
  
  disassembleChunk(chunk, "test chunk");
  freeChunk(&chunk);
}
