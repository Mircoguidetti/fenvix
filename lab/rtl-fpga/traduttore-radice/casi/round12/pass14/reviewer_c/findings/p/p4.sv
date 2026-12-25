module p4(input clk, c, input [7:0] a, b, output [7:0] o); logic [99:0] m; initial for (int i = 0; i < 100; i++) m[i] <= i[0]; assign o = m[a[2:0] +: 8]; endmodule
