package lox

Op_Code :: enum byte {
  Return,
  Negate,
  Add,
  Subtract,
  Multiply,
  Divide,
  Constant,
  Nil,
  True,
  False,
}
