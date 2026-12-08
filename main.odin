package lox

import "core:fmt"
import "core:os"

main :: proc() {
  initVM()

  if len(os.args) == 1 {
    repl()
  } else if len(os.args) == 2 {
    runFile(os.args[1])
  } else {
    fmt.eprintln("Usage: odin-lox [path]")
    os.exit(64)
  }

  freeVM()
}

repl :: proc() {
  line := make([]byte, 1024)

  for {
    fmt.printf("> ")

    n, err := os.read(os.stdin, line[:])

    if n == 0 {
      fmt.println()
      break
    }

    interpret(string(line[:n]))
  }

  delete(line)
}

runFile :: proc(path: string) {
  source := readFile(path)
  result := interpret(source)

  if result == .CompileError {os.exit(65)}
  if result == .RuntimeError {os.exit(70)}
}

readFile :: proc(path: string) -> string {
  file, openErr := os.open(path)

  if openErr != nil {
    fmt.eprintfln("Could not open file \"%v\"", path)
    os.exit(74)
  }

  bytes, readErr := os.read_entire_file(file, context.allocator)

  switch readErr {
  case .Out_Of_Memory:
    fmt.eprintfln("Not enough memory to read \"%v\"", path)
    os.exit(74)

  case:
    fmt.eprintfln("Could not read \"%v\"", path)
    os.exit(74)
  }

  os.close(file)

  return string(bytes)
}
