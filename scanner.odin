package lox

import "core:strings"
TokenType :: enum {
  // Single-character tokens.
  LeftParen,
  RightParen,
  LeftBrace,
  RightBrace,
  Comma,
  Dot,
  Minus,
  Plus,
  Semicolon,
  Slash,
  Star,

  // One or two character tokens.
  Bang,
  BangEqual,
  Equal,
  EqualEqual,
  Greater,
  GreaterEqual,
  Less,
  LessEqual,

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
  type:   TokenType,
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

initScanner :: proc(source: string) {
  scanner = new(Scanner)
  scanner.source = source
  scanner.line = 1
}

freeScanner :: proc() {
  free(scanner)
}

scanToken :: proc() -> Token {
  skipWhitespace()
  scanner.start = scanner.current

  if isAtEnd() {return makeToken(.Eof)}

  c := advance()

  if (isDigit(c)) {return makeNumber()}
  if (isAlpha(c)) {return makeIdentifier()}

  switch c {
  case '(':
    return makeToken(.LeftParen)
  case ')':
    return makeToken(.RightParen)
  case '{':
    return makeToken(.LeftBrace)
  case '}':
    return makeToken(.RightBrace)
  case ';':
    return makeToken(.Semicolon)
  case ',':
    return makeToken(.Comma)
  case '.':
    return makeToken(.Dot)
  case '-':
    return makeToken(.Minus)
  case '+':
    return makeToken(.Plus)
  case '/':
    return makeToken(.Slash)
  case '*':
    return makeToken(.Star)

  case '!':
    return makeToken(match('=') ? .BangEqual : .Bang)
  case '=':
    return makeToken(match('=') ? .EqualEqual : .Equal)
  case '<':
    return makeToken(match('=') ? .LessEqual : .Less)
  case '>':
    return makeToken(match('=') ? .GreaterEqual : .Greater)

  case '"':
    return makeString()
  }

  return errorToken("Unexpected character.")
}

makeString :: proc() -> Token {
  for peek() != '"' && !isAtEnd() {
    if peek() == '\n' {scanner.line += 1}
    advance()
  }

  if isAtEnd() {return errorToken("Unterminated string.")}

  advance()

  return makeToken(.String)
}

makeNumber :: proc() -> Token {
  for isDigit(peek()) {advance()}

  if peek() == '.' && isDigit(peekNext()) {
    advance()

    for isDigit(peek()) {advance()}
  }

  return makeToken(.Number)
}

makeIdentifier :: proc() -> Token {
  for isAlpha(peek()) || isDigit(peek()) {advance()}
  return makeToken(identifierType())
}

identifierType :: proc() -> TokenType {

  checkKeyword :: proc(
    start, length: int,
    rest: string,
    type: TokenType,
  ) -> TokenType {
    if scanner.current - scanner.start != start + length {return .Identifier}

    subject := scanner.source[scanner.start:start]
    if strings.compare(subject, rest) == 0 {return type}

    return .Identifier
  }

  switch scanner.source[scanner.start] {
  case 'a':
    return checkKeyword(1, 2, "nd", .And)
  case 'c':
    return checkKeyword(1, 4, "lass", .Class)
  case 'e':
    return checkKeyword(1, 3, "lse", .Else)
  case 'i':
    return checkKeyword(1, 1, "f", .If)
  case 'n':
    return checkKeyword(1, 2, "il", .Nil)
  case 'o':
    return checkKeyword(1, 1, "r", .Or)
  case 'p':
    return checkKeyword(1, 4, "rint", .Print)
  case 'r':
    return checkKeyword(1, 5, "eturn", .Return)
  case 's':
    return checkKeyword(1, 4, "uper", .Super)
  case 'v':
    return checkKeyword(1, 2, "ar", .Var)
  case 'w':
    return checkKeyword(1, 4, "hile", .While)
  case 'f':
    if (scanner.current - scanner.start > 1) {
      switch scanner.source[scanner.start + 1] {
      case 'a':
        return checkKeyword(2, 3, "lse", .False)
      case 'o':
        return checkKeyword(2, 1, "r", .For)
      case 'u':
        return checkKeyword(2, 1, "n", .Fun)
      }
    }
    break
  case 't':
    if (scanner.current - scanner.start > 1) {
      switch scanner.source[scanner.start + 1] {
      case 'h':
        return checkKeyword(2, 2, "is", .This)
      case 'r':
        return checkKeyword(2, 2, "ue", .True)
      }
    }
    break
  }

  return .Identifier
}

isAtEnd :: proc() -> bool {
  return scanner.current >= len(scanner.source)
}

advance :: proc() -> byte {
  scanner.current += 1
  return scanner.source[scanner.current - 1]
}

peek :: proc() -> byte {
  return scanner.source[scanner.current]
}

peekNext :: proc() -> byte {
  if isAtEnd() {return 0}
  return scanner.source[scanner.current + 1]
}

match :: proc(expected: byte) -> bool {
  if isAtEnd() {return false}
  if peek() != expected {return false}

  scanner.current += 1
  return true
}

isDigit :: proc(c: byte) -> bool {
  return c >= '0' && c <= '9'
}

isAlpha :: proc(c: byte) -> bool {
  return c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z' || c == '_'
}

skipWhitespace :: proc() {
  for {
    switch c := peek(); c {
    case '\n':
      scanner.line += 1
      fallthrough
    case ' ', '\r', '\t':
      advance()
    case '/':
      if peekNext() == '/' {
        for peek() != '\n' && !isAtEnd() {advance()}
      } else {
        return
      }
    case:
      return
    }
  }
}

lexeme :: proc() -> string {
  return scanner.source[scanner.start:scanner.current]
}

makeToken :: proc(type: TokenType) -> Token {
  return {type, lexeme(), scanner.line}
}

errorToken :: proc(message: string) -> Token {
  return {.Error, message, scanner.line}
}
