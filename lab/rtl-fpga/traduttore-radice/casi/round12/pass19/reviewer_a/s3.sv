module s3(input clk, input [2:0] a, output [15:0] o, p); typedef logic [1:0][1:0][3:0] cube; assign o = cube'{default: 4'd5}; cube q; assign q = '{default: 4'd5}; assign p = q; endmodule
