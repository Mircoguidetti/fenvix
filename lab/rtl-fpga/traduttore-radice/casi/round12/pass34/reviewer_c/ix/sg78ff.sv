module t(input clk, input [3:0] i, input signed [3:0] m, input [2:0] n, input [15:0] a, input s, output reg [15:0] y);
reg [7:-8] v=0; always @(posedge clk) v[$signed(a[2:0])] <= s; always @* y = v;
endmodule
