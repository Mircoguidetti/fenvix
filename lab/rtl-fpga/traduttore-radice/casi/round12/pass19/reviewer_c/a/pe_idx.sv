module t(input clk, input [7:0] d, output reg [15:0] q);
wire [7:0] w = 8'hA5; 
always @(posedge clk) q[w[8:5]] <= d[0];
endmodule
