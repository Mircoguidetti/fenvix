



module n5(input clk, input signed [2:0] p, input [7:0] d, output logic [7:0][7:0] o); always_ff @(posedge clk) o[p - 3'sd1] <= d; endmodule


