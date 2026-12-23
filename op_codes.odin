package lox

Op_Code :: enum byte {
  // Control structures
  Return,

  // Unary ops
  Negate,
  Not,

  // Binary numerical ops
  Add,
  Subtract,
  Multiply,
  Divide,

  // Binary boolean ops
  Equal,
  Greater,
  Less,

  // Literals
  Constant,
  Nil,
  True,
  False,
}
