module t(input clk, input [3:0] i, input signed [3:0] m, input [2:0] n, input [15:0] a, input s, output reg [15:0] y);
reg [15:0] v [7:-8]; always @(posedge clk) v[m] <= a; always @* y = v[$signed(i[2:0])];
endmodule
