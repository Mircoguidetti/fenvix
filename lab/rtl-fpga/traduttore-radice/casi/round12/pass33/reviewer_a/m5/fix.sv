module t(input clk, input [15:0] v, input [15:0] g, output logic y); wire [31:0] p = v * g; assign y = p[31:16] == 16'd777; endmodule
