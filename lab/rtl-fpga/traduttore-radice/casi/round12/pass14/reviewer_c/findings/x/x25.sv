module x25(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] m [0:15]; assign o = m[b[3:0]]; always_comb begin for (int i = 0; i < 16; i++) m[i] = 0; m[a[3:0] + 1] = b; end endmodule
