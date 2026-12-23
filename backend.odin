package lox

import "core:strconv"

Precedence :: enum {
  None,
  Assignment, // =
  Or, // or
  And, // and
  Equality, // == !=
  Comparison, // < > <= >=
  Term, // + -
  Factor, // * /
  Unary, // ! -
  Call, // . ()
  Primary,
}

active_chunk: ^Chunk

current_chunk :: proc() -> ^Chunk {
  return active_chunk
}

emit_byte :: proc {
  emit_raw,
  emit_op,
}

emit_raw :: proc(byte: byte) {
  write_chunk(current_chunk(), byte, parser.previous.line)
}

emit_op :: proc(op: Op_Code) {
  write_chunk(current_chunk(), u8(op), parser.previous.line)
}

emit_bytes :: proc(op: Op_Code, operand: byte) {
  write_chunk(current_chunk(), u8(op), parser.previous.line)
  write_chunk(current_chunk(), operand, parser.previous.line)
}

make_constant :: proc(value: Value) -> byte {
  index := add_constant(current_chunk(), value)

  if index > max(byte) {
    error("Too many constants in one chunk.")
    return 0
  }

  return index
}

emit_constant :: proc(value: Value) {
  emit_bytes(.Constant, make_constant(value))
}

emit_return :: proc() {
  emit_byte(.Return)
}


// ? Expressions


number :: proc() {
  value, ok := strconv.parse_f64(parser.previous.lexeme)
  emit_constant({type = .Number, as = value})
}

unary :: proc() {
  op_type := parser.previous.type

  parse_precedence(.Unary)

  #partial switch op_type {
    case .Minus: emit_byte(.Negate)
    case: unreachable()
  }
}

grouping :: proc() {
  expression()
  consume(.Right_Paren, "Expected ')' after expression.")
}

binary :: proc() {
  op_type := parser.previous.type
  rule := get_rule(op_type)
  parse_precedence(Precedence(int(rule.precedence) + 1))

  #partial switch op_type {
    case .Plus: emit_byte(.Add)
    case .Minus: emit_byte(.Subtract)
    case .Star: emit_byte(.Multiply)
    case .Slash: emit_byte(.Divide)
    case: unreachable()
  }
}

literal :: proc() {
  #partial switch parser.previous.type {
    case .Nil: emit_byte(.Nil)
    case .True: emit_byte(.True)
    case .False: emit_byte(.False)
    case: unreachable()
  }
}
