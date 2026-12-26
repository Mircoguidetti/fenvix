

module n3(input clk, input signed [2:0] p, input [7:0] d, output logic [63:0] o); always_ff @(posedge clk) o[p*8 +: 8] <= d; endmodule




