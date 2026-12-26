module t(input clk, input [1:0] a, output reg [0:3] q);
always_ff @(posedge clk) q <= '{a[0], a[1], 1'b0, 1'b1};
endmodule
