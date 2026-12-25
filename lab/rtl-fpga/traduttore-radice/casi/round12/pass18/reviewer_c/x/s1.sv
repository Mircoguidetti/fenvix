module t(input clk, input [7:0] a, b, output logic [15:0] x, output logic [15:0] y); always_ff @(posedge clk) x <= {<<{a, b}}; assign y = signed'(8'({<<{a}})); endmodule
