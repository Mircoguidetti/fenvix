module t(input clk, input [3:0] i, input signed [3:0] m, input [2:0] n, input [15:0] a, input s, output reg [15:0] y);
reg [0:15] v = 0; always @(posedge clk) v[m + 4'sd1] <= s; always @* y = v;
endmodule
