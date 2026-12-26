// m1 macros
`define ADD(x, y = 3) (x + y)
`define CAT(p, q) p``_``q
`define S(x) `"x`"
module t(input [7:0] a, output [31:0] g, h); wire [7:0] a_b = a; wire [15:0] w = `S(ab); assign g = {8'(`ADD(a)), 8'(`ADD(a, 4)), w} + `CAT(a, b); assign h = {8'(a + 3), 8'(a + 4), 16'h6162} + a; endmodule
