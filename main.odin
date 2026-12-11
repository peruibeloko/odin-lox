package lox

import "core:fmt"
import "core:os"

main :: proc() {
  init_vm()

  if len(os.args) == 1 {
    repl()
  } else if len(os.args) == 2 {
    run_file(os.args[1])
  } else {
    fmt.eprintln("Usage: odin-lox [path]")
    os.exit(64)
  }

  free_vm()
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

run_file :: proc(path: string) {
  source := read_file(path)
  result := interpret(source)

  if result == .Compile_Error { os.exit(65) }
  if result == .Runtime_Error { os.exit(70) }
}

read_file :: proc(path: string) -> string {
  file, err_open := os.open(path)

  if err_open != nil {
    fmt.eprintfln("Could not open file \"%v\"", path)
    os.exit(74)
  }

  bytes, err_read := os.read_entire_file(file, context.allocator)

  switch err_read {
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
