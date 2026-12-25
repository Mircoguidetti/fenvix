module x13(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] m [16]; assign o = m[b[3:0]]; always_ff @(posedge clk) for (int i = 0; i < 20; i++) if (a[i%8]) m[i] <= b; endmodule
