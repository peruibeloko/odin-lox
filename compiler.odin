#+feature dynamic-literals

package lox

import "core:fmt"
Parse_Rule :: struct {
  prefix:     proc(),
  infix:      proc(),
  precedence: Precedence,
}

rules := map[Token_Type]Parse_Rule {
  .Left_Paren    = {grouping, nil, .None},
  .Right_Paren   = {nil, nil, .None},
  .Left_Brace    = {nil, nil, .None},
  .Right_Brace   = {nil, nil, .None},
  .Comma         = {nil, nil, .None},
  .Dot           = {nil, nil, .None},
  .Minus         = {unary, binary, .Term},
  .Plus          = {nil, binary, .Term},
  .Semicolon     = {nil, nil, .None},
  .Slash         = {nil, binary, .Factor},
  .Star          = {nil, binary, .Factor},
  .Bang          = {unary, nil, .None},
  .Bang_Equal    = {nil, binary, .Equality},
  .Equal         = {nil, nil, .None},
  .Equal_Equal   = {nil, binary, .Equality},
  .Greater       = {nil, binary, .Comparison},
  .Greater_Equal = {nil, binary, .Comparison},
  .Less          = {nil, binary, .Comparison},
  .Less_Equal    = {nil, binary, .Comparison},
  .Identifier    = {nil, nil, .None},
  .String        = {nil, nil, .None},
  .Number        = {number, nil, .None},
  .And           = {nil, nil, .None},
  .Class         = {nil, nil, .None},
  .Else          = {nil, nil, .None},
  .False         = {literal, nil, .None},
  .For           = {nil, nil, .None},
  .Fun           = {nil, nil, .None},
  .If            = {nil, nil, .None},
  .Nil           = {literal, nil, .None},
  .Or            = {nil, nil, .None},
  .Print         = {nil, nil, .None},
  .Return        = {nil, nil, .None},
  .Super         = {nil, nil, .None},
  .This          = {nil, nil, .None},
  .True          = {literal, nil, .None},
  .Var           = {nil, nil, .None},
  .While         = {nil, nil, .None},
  .Error         = {nil, nil, .None},
  .Eof           = {nil, nil, .None},
}

end_compiler :: proc() {
  emit_return()

  if !parser.had_error {
    disassemble_chunk(current_chunk()^, "code")
  }
}

parse_precedence :: proc(precedence: Precedence) {
  advance()

  prefix_rule := get_rule(parser.previous.type).prefix

  if prefix_rule == nil {
    fmt.eprintfln("parser state %v", parser)
    error("Expected expression.")
    return
  }

  prefix_rule()

  for precedence <= get_rule(parser.current.type).precedence {
    advance()
    infix_rule := get_rule(parser.previous.type).infix
    infix_rule()
  }
}

get_rule :: proc(type: Token_Type) -> Parse_Rule {
  return rules[type]
}

expression :: proc() {
  parse_precedence(.Assignment)
}
