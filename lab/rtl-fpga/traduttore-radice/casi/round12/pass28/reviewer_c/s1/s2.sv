



module s2(input signed [15:0] i, input [7:0] d, output logic [15:0] v);
 always_comb begin v[7:0] = d; if (i > -1 && i < 8) v[i] = d[0]; end
 always_comb begin v[15:8] = d; if (i >= 8 && i < 16) v[i] = d[1]; end
endmodule
























