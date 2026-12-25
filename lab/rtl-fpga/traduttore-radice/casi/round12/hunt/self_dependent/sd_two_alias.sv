module sdm(input [15:0] i, output [15:0] o); assign o = {i[7:0] ^ 8'h3c, i[3:0], i[3:0] + 4'd1}; endmodule
module sd_two_alias(input clk, input [3:0] a, output [15:0] y); wire [15:0] x, z; assign z = {x[15:4], a}; sdm u(z, x); assign y = x; endmodule
