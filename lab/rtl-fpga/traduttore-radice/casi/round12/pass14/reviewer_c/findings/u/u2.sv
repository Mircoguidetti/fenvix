module u2(input clk, input [2:0] a, input b, output logic [7:0] o); always_ff @(posedge clk) o[a] <= b; endmodule
