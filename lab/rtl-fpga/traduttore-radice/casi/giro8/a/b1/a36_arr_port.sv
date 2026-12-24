module c(input clk, input [3:0] x [0:2], output reg [3:0] y [2:0]); always @(posedge clk) y <= x; endmodule
module a36_arr_port(input clk, input [3:0] a, input [3:0] b, output reg [11:0] q);
wire [3:0] x [0:2]; wire [3:0] y [2:0]; assign x[0] = a; assign x[1] = b; assign x[2] = a ^ b; c u(clk, x, y); always @(posedge clk) q <= {y[0], y[1], y[2]};
endmodule
