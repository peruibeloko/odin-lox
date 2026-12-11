package lox

Parser :: struct {
  previous: Token,
  current:  Token,
}

parser: ^Parser

error_at_current :: proc() {

}

error ::proc() {

}

error_at :: proc() {

}

compile :: proc(source: string, chunk: ^Chunk) -> bool {
  init_scanner(source)
  advance()
  expression()
  consume(.Eof, "Expected end of expression.")
  return true
}

advance :: proc() {
  parser.previous = parser.current

  for {
    parser.current = scan_token()
    if (parser.current.type != .Error) {break}

    error_at_current(parser.current.lexeme)
  }
}

consume :: proc() {

}

expression :: proc() {

}
