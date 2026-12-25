module xe1(input clk, input [7:0] a, b, c, output logic [8:0] y);
 wire [31:0] diff = a - b; assign y = {c, diff[31]};
endmodule
