module p02(input clk, input [2:0] a, b, output logic [3:0] y); // mixed-width comparisons that wrap, as pointers
logic [2:0] d; assign d = a - b; always_ff @(posedge clk) begin y[0] <= d < 4; y[1] <= a - b < 4; y[2] <= (a + 1) == b; y[3] <= 3'(a + 1) == b; end endmodule
