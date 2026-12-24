module v_defparam(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
v_defparam_c u(.clk(clk), .d(d), .q(q)); defparam u.W = 5; defparam u.K = 3;
always @(posedge clk) p <= u.r;
endmodule
module v_defparam_c(input clk, input [7:0] d, output [31:0] q); parameter W = 8; parameter K = 1; reg [W-1:0] r; always @(posedge clk) r <= d + K; assign q = r; endmodule
