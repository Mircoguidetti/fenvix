module t(input clk, input [15:0] a, output logic [31:0] x); logic [15:0] r; assign r = {<<8{a}}; always_comb x = unsigned'({<<8{a}}); endmodule
