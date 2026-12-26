//C clk=2
module w5(input clk, input [94:0] a, input [9:0] b, input z, output logic [63:0] y); wire [94:0] A = 95'h7; wire [9:0] B = 10'h3ff; wire [3:0] K = 4'd9; assign y = z ? b[9:7] + B[14:12] : 1; endmodule
