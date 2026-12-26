module sl3(input clk, input [31:0] a, output logic [31:0] z); wire [31:0] c = 32'h12345678; assign z = {<<40{c}} ^ a; endmodule
