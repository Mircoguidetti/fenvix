module lanes_latch(input clk, input [3:0] i, j, input d, output logic [15:0] v);
always_comb begin v[7:0] = 0; if (i < 8) v[i] = d; end
always_comb begin v[15:8] = 0; if (j >= 8) v[j] = d; end
endmodule
