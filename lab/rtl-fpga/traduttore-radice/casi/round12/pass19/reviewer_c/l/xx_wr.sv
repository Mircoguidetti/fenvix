module t(input clk, input [2:0] a, input [7:0] d, output reg [7:0] q);
always @(posedge clk) q[a / a] <= d[0];
endmodule
