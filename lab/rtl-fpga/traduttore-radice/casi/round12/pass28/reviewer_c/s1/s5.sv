















module s5(input clk, input [15:0] i, input [7:0] d, output logic [63:0] v);
 always_comb begin v[31:0] = d; if (i < 4) v[i[1:0]*8 +: 8] = d; end
 always_comb begin v[63:32] = d; if (i < 4) v[(i+4)*8 +: 8] = d; end
endmodule












