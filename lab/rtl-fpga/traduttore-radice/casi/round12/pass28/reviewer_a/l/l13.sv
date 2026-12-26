module l13(input en, input [2:0] i, input [3:0] d, output logic [23:0] v);
 for (genvar g = 0; g < 4; g++) always_latch if (en && i < 6) v[g*6 + i] = d[g];
endmodule
