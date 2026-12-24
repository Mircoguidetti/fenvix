//C clk=2
module a_pow(input [7:0] a, input [3:0] b, input signed [3:0] sb, input signed [7:0] sa, output [15:0] y, output signed [15:0] z, output [31:0] k);
 assign y = a ** b; assign z = sa ** sb; assign k = 2 ** b;
endmodule
