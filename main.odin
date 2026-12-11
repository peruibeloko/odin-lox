package lox

import "core:bufio"
import "core:fmt"
import "core:log"
import "core:os"

main :: proc() {
  context.logger = log.create_console_logger()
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
  free_all(context.temp_allocator)
}

repl :: proc() {
  scanner: bufio.Scanner
  stdin := os.to_stream(os.stdin)
  bufio.scanner_init(&scanner, stdin, context.temp_allocator)

  for {
    fmt.printf("> ")

    if !bufio.scanner_scan(&scanner) { break }

    line := bufio.scanner_text(&scanner)
    
    interpret(line)
  }

  if err := bufio.scanner_error(&scanner); err != nil {
    fmt.eprintln("error reading input: %v", err)
  }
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
