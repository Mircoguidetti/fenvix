module x03(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] m [16]; assign o = m[b[3:0]]; always_ff @(posedge clk) m[a[3:0] + 4'd1] <= b; endmodule
