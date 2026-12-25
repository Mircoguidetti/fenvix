module x20(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] m [4][4]; assign o = m[b[1:0]][b[3:2]]; always_ff @(posedge clk) m[a[1:0]][a[3:2] + 1] <= b; endmodule
