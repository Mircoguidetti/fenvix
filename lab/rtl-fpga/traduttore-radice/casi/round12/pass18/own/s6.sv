module s6(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output logic [15:0] o); always_ff @(posedge clk) o[a[0] ? c : 4'sd2] <= b[0]; endmodule
