module hh7(input clk, en, input [7:0] a, output logic [7:0] y); logic t; initial t <= 1; wire g; assign g = ~(clk & t); always @(posedge g) y <= a; always @(posedge clk) t <= en; endmodule
