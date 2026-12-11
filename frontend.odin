package lox

import "core:fmt"

Parser :: struct {
  previous:   Token,
  current:    Token,
  had_error:  bool,
  panic_mode: bool,
}

parser: ^Parser

error_at_current :: proc(message: string) {
  error_at(parser.current, message)
}

error :: proc(message: string) {
  error_at(parser.previous, message)
}

error_at :: proc(token: Token, message: string) {
  if parser.panic_mode { return }
  parser.panic_mode = true

  fmt.eprintf("[line %v] Error", token.line)

  if token.type == .Eof {
    fmt.eprintf(" at end")
  } else if token.type == .Error {
    // great, report an error at an error token
  } else {
    fmt.eprintf(" at '%v'", token.lexeme)
  }

  fmt.eprintfln(": %v", message)

  parser.had_error = true
}

compile :: proc(source: string, chunk: ^Chunk) -> bool {
  init_scanner(source)

  active_chunk = new(Chunk)

  parser.had_error = false
  parser.panic_mode = false

  advance()
  expression()
  consume(.Eof, "Expected end of expression.")
  end_compiler()

  return !parser.had_error
}

advance :: proc() {
  parser.previous = parser.current

  for {
    parser.current = scan_token()
    if (parser.current.type != .Error) { break }

    error_at_current(parser.current.lexeme)
  }
}

consume :: proc(expected: Token_Type, message: string) {
  if parser.current.type == expected {
    advance()
    return
  }

  error_at_current(message)
}
