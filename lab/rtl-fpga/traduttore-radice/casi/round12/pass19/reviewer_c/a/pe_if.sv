module t(input clk, input [7:0] d, output reg [7:0] q);
wire [7:0] w = 8'hA5; 
always @(posedge clk) if (w[10:3] == 8'h14) q <= d; else q <= q + 1;
endmodule
