module d3(input clk, input [3:0] i, input d, output logic [7:0] m); always_ff @(posedge clk) m[i] <= d; endmodule
