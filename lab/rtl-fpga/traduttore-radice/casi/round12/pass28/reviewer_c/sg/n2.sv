
module n2(input clk, input signed [3:0] p, input d, output logic [15:0] o); always_ff @(posedge clk) o[p] <= d; endmodule





