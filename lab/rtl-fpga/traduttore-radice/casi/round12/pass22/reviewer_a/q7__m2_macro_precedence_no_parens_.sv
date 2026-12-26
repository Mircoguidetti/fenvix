// m2 macro precedence no parens, comments
`define W 2+1 // width
`define M(x) x*2
module t(input [7:0] a, output [31:0] g, h); assign g = a * `W + `M(a + 1); assign h = 32'(a) * 2 + 1 + a + 2; endmodule
