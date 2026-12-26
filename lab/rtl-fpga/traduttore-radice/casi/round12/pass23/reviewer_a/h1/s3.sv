//# s3
localparam W = 4;
module t (input clk, input [15:0] a, output [15:0] o); 
wire [W-1:0] y = a; 
localparam W = 8; wire [W-1:0] x = a; assign o = {x, y}; endmodule
