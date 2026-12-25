module x26(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] m [16:1]; assign o = m[b[3:0] + 1]; always_ff @(posedge clk) m[a[3:0]] <= b; endmodule
