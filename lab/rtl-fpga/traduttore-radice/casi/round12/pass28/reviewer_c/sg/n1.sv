module n1(input clk, input signed [3:0] p, input [1:0] d, output logic [15:0][1:0] o); always_ff @(posedge clk) o[p] <= d; endmodule






