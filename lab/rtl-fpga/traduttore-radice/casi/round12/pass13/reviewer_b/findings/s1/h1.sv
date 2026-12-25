module h1(input clk, input [3:0] a, output logic [3:0] q, output [3:0] y, output logic [3:0] z); always_ff @(posedge clk) q <= #1 a; assign #3 y = a; always @* z = #2 a+q; endmodule
