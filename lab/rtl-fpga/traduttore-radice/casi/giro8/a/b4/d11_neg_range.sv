module d11_neg_range(input clk, input [3:0] a, input [1:0] b, input s, output reg [3:-4] q, output reg [7:0] r); reg [3:-4] t = 8'h3C; always @(posedge clk) begin if (s) t[-1:-3] <= a; if (b[0]) t[3] <= a[0]; q <= t; r <= t[1:-2]; end
endmodule
