module s7(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output logic [15:0] o); always_ff @(posedge clk) o[4'(c)] <= b[0]; endmodule
