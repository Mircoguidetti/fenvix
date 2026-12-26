module a5(input en, input [2:0] i, input [3:0] d, output logic [11:0] v);
 always_latch if (en && i < 6) v[i] = d[0];
 always_latch if (!en && i < 6) v[6 + i] = d[1];
endmodule
