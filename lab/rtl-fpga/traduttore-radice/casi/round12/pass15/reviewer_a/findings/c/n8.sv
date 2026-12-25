module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] c = 8'h13; wire [7:0] k = 8'h3; assign o=c^k^d; endmodule
