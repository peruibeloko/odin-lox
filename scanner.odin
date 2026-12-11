package lox

import "core:strings"

Token_Type :: enum {
  // Single-character tokens.
  Left_Paren,
  Right_Paren,
  Left_Brace,
  Right_Brace,
  Comma,
  Dot,
  Minus,
  Plus,
  Semicolon,
  Slash,
  Star,

  // One or two character tokens.
  Bang,
  Bang_Equal,
  Equal,
  Equal_Equal,
  Greater,
  Greater_Equal,
  Less,
  Less_Equal,

  // Literals.
  Identifier,
  String,
  Number,

  // Keywords.
  And,
  Class,
  Else,
  False,
  For,
  Fun,
  If,
  Nil,
  Or,
  Print,
  Return,
  Super,
  This,
  True,
  Var,
  While,
  Error,
  Eof,
}

Token :: struct {
  type:   Token_Type,
  lexeme: string,
  line:   int,
}

Scanner :: struct {
  source:  string,
  start:   int,
  current: int,
  line:    int,
}

scanner: ^Scanner

init_scanner :: proc(source: string) {
  scanner = new(Scanner)
  scanner.source = source
  scanner.line = 1
}

free_scanner :: proc() {
  free(scanner)
}

scan_token :: proc() -> Token {

  skip_whitespace()

  scanner.start = scanner.current

  if is_at_end() { return make_token(.Eof) }


  c := advance()


  if (is_digit(c)) {

    return make_number()
  }
  if (is_alpha(c)) { return make_identifier() }

  switch c {
    case '(': return make_token(.Left_Paren)
    case ')': return make_token(.Right_Paren)
    case '{': return make_token(.Left_Brace)
    case '}': return make_token(.Right_Brace)
    case ';': return make_token(.Semicolon)
    case ',': return make_token(.Comma)
    case '.': return make_token(.Dot)
    case '-': return make_token(.Minus)
    case '+': return make_token(.Plus)
    case '/': return make_token(.Slash)
    case '*': return make_token(.Star)

    case '!': return make_token(match('=') ? .Bang_Equal : .Bang)
    case '=': return make_token(match('=') ? .Equal_Equal : .Equal)
    case '<': return make_token(match('=') ? .Less_Equal : .Less)
    case '>': return make_token(match('=') ? .Greater_Equal : .Greater)

    case '"': return make_string()
  }

  return error_token("Unexpected character.")
}

make_string :: proc() -> Token {
  for peek() != '"' && !is_at_end() {
    if peek() == '\n' { scanner.line += 1 }
    advance()
  }

  if is_at_end() { return error_token("Unterminated string.") }

  advance()

  return make_token(.String)
}

make_number :: proc() -> Token {

  peekResult := peek()

  for is_digit(peek()) {
    advance()
  }

  if peek() == '.' && is_digit(peek_next()) {
    advance()

    for is_digit(peek()) { advance() }
  }

  return make_token(.Number)
}

make_identifier :: proc() -> Token {
  for is_alpha(peek()) || is_digit(peek()) { advance() }
  return make_token(identifier_type())
}

identifier_type :: proc() -> Token_Type {

  check_keyword :: proc(
    start, length: int,
    rest: string,
    type: Token_Type,
  ) -> Token_Type {
    if scanner.current - scanner.start != start + length { return .Identifier }

    subject := scanner.source[scanner.start:start]
    if strings.compare(subject, rest) == 0 { return type }

    return .Identifier
  }

  switch scanner.source[scanner.start] {
    case 'a': return check_keyword(1, 2, "nd", .And)
    case 'c': return check_keyword(1, 4, "lass", .Class)
    case 'e': return check_keyword(1, 3, "lse", .Else)
    case 'i': return check_keyword(1, 1, "f", .If)
    case 'n': return check_keyword(1, 2, "il", .Nil)
    case 'o': return check_keyword(1, 1, "r", .Or)
    case 'p': return check_keyword(1, 4, "rint", .Print)
    case 'r': return check_keyword(1, 5, "eturn", .Return)
    case 's': return check_keyword(1, 4, "uper", .Super)
    case 'v': return check_keyword(1, 2, "ar", .Var)
    case 'w': return check_keyword(1, 4, "hile", .While)
    case 'f':
      if (scanner.current - scanner.start > 1) {
        switch scanner.source[scanner.start + 1] {
          case 'a': return check_keyword(2, 3, "lse", .False)
          case 'o': return check_keyword(2, 1, "r", .For)
          case 'u': return check_keyword(2, 1, "n", .Fun)
        }
      }
      break
    case 't':
      if (scanner.current - scanner.start > 1) {
        switch scanner.source[scanner.start + 1] {
          case 'h': return check_keyword(2, 2, "is", .This)
          case 'r': return check_keyword(2, 2, "ue", .True)
        }
      }
      break
  }

  return .Identifier
}

@(private = "file")
is_at_end :: proc() -> bool {
  return scanner.current >= len(scanner.source)
}

@(private = "file")
advance :: proc() -> byte {
  scanner.current += 1
  return scanner.source[scanner.current - 1]
}

@(private = "file")
peek :: proc() -> byte {
  if scanner.current >= len(scanner.source) { return 0 }
  return scanner.source[scanner.current]
}

peek_next :: proc() -> byte {
  if is_at_end() { return 0 }
  return scanner.source[scanner.current + 1]
}

match :: proc(expected: byte) -> bool {
  if is_at_end() { return false }
  if peek() != expected { return false }

  scanner.current += 1
  return true
}

is_digit :: proc(c: byte) -> bool {
  return c >= '0' && c <= '9'
}

is_alpha :: proc(c: byte) -> bool {
  return c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z' || c == '_'
}

skip_whitespace :: proc() {
  for {
    switch c := peek(); c {
      case '\n':
        scanner.line += 1
        fallthrough
      case ' ', '\r', '\t': advance()
      case '/': if peek_next() == '/' {
            for peek() != '\n' && !is_at_end() { advance() }
          } else {
            return
          }
      case: return
    }
  }
}

lexeme :: proc() -> string {
  return scanner.source[scanner.start:scanner.current]
}

make_token :: proc(type: Token_Type) -> Token {
  return {type, lexeme(), scanner.line}
}

error_token :: proc(message: string) -> Token {
  return {.Error, message, scanner.line}
}
