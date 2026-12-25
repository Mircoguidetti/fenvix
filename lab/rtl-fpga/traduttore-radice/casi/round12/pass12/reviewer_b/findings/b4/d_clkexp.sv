//T d_clkexp
module d_clkexp(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
wire g = clk & (a/a == 1); always_ff @(posedge clk) y <= b; assign z = g;
endmodule
