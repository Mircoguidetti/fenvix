module t(input clk, input [3:0] a, b, output reg [7:0] q);
wire [7:0] z;
reg t=0; integer k; always @(posedge clk) for (k=0;k<4;k=k+1) t = a[k];
wire tt = t & b[0]; always @(posedge tt) q <= q + 1;
endmodule
