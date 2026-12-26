module q8(input en, e2, input [3:0] i, j, input [7:0] a, b, output logic [11:0] v);
 always_latch if (en && i < 6) v[i] = a[0]; always_latch if (e2 && j >= 6 && j < 12) v[j] = b[0]; 
endmodule
