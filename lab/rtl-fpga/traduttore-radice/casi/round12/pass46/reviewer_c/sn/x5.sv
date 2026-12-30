module x5(input logic signed [3:0][7:0] v, input signed [7:0] a, input [1:0] i, input clk, output logic c); always_ff @(posedge clk) c <= v[0] < a; endmodule
