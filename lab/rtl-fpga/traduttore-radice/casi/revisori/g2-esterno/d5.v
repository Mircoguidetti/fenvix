module t(input clk, input [3:0] d, input en, output reg [3:0] q, output [3:0] y); 
 always @(posedge clk) q <= en ? d : 4'bz; assign y = en ? 4'bz : d; endmodule
