module k_unused_input_clk(input clk, clk2, input [3:0] a, output logic [3:0] q, output [3:0] w); always_ff @(posedge clk) q <= a; assign w = {4{clk2}} & q; endmodule
