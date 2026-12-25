module b3(input clk, input [2:0] i, input [7:0] d, output logic [7:0] v, w); always_comb begin v = 0; v[i+1] = 1; w = 0; w[i-1] = 1; end endmodule
