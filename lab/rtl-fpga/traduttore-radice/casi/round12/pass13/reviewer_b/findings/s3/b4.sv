module b4(input clk, input [4:0] i, input [7:0] d, output logic [7:0] v, w, x); always_comb begin v = 0; v[i>>1] = 1; w = 0; w[i[4:1]] = 1; x = 0; x[i & 5'd15] = 1; end endmodule
