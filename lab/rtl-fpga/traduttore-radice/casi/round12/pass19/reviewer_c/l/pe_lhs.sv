module t(input clk, input [7:0] d, output reg [7:0] q);
wire [5:0] w = 6'h15;
always @(posedge clk) q[w[7:5]] <= d[0];
endmodule
