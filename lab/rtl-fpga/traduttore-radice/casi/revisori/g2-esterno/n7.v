module t(input clk, input a, b, input [3:0] x, output [7:0] z); reg [7:0] m = 8'hA5; always @(posedge clk) begin if (a) m[x[1:0] +: 4] <= x; end assign z = m; endmodule
