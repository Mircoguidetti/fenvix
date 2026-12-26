//# esc
module t(input clk, input [7:0] a, output [7:0] o); wire [7:0] \a+b = a + 1; wire [7:0] \a.b = a + 2; wire [7:0] \x[0] = 5; wire [3:0] x = a[3:0]; assign o = \a+b ^ \a.b + \x[0] + x[0]; endmodule
