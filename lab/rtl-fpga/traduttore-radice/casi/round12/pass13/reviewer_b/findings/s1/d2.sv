module d2(input clk, input [2:0] i, input d, output logic [7:0] m); always_ff @(posedge clk) m[i+1] <= d; endmodule
