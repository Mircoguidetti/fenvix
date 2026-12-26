//C clk=2
module pz1(input clk, input [30:0] a, input signed [7:0] b, input signed [63:0] c, output logic [63:0] y); wire [63:0] v1; assign v1 = 33'((1'(70'sh3fffffffffffffffff) & {4{70'h46}})); wire signed [64:0] v0; assign v0 = (~^((b > a)) % ~^((b > a))); assign y = ((~((v0 ? 32'sh80000000 : v1)) % 2'sh2) && (2 ** c)); endmodule
