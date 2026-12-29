module t(input clk, input [3:0] a, b, output reg [7:0] q);
wire [7:0] z;
reg t=0; always @(posedge clk) begin if (a[1]) t = 0; if (a[0]) t = 1; end
wire tt = t & b[0]; always @(posedge tt) q <= q + 1;
endmodule
