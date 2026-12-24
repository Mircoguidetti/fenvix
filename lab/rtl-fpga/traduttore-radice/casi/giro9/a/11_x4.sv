// @ x4 - clk=2
module x4(input [30:0] a, input [127:0] v, input [31:0] i, input [30:0] c, output [30:0] o, output p); assign o = a % (v[i -: 8] % c); assign p = ^(a % (v[i -: 8] % c)); endmodule
