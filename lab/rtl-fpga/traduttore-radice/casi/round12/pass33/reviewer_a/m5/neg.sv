module t(input clk, input [31:0] a, b, output logic y); wire [31:0] m = -a; wire [31:0] n = a - b; assign y = m[31:8] == 24'h123456 || n[31:16] == 16'hBEEF; endmodule
