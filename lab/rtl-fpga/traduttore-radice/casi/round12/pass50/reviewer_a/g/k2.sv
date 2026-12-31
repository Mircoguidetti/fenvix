module t(input [3:0] i, input [1:0] j, input [4:0] d, output logic [8:0][11:0][4:0] g, h, output logic [7:0] a);
 always_comb begin g='0; g[i+j][4] = d; end
 always_comb begin h='0; for (int k=0;k<9;k++) if (int'(i+j)==k) h[k][4] = d; end
 assign a = int'(i+j);
endmodule
