module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
genvar i; generate for (i=0;i<4;i=i+1) begin: g reg [i:0] r; always @(posedge clk) r <= a; assign w[i] = ^r; end endgenerate assign w[7:4]=g[2].r; always @(posedge clk) q <= g[3].r;
endmodule
