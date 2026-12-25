module c1(input clk, input [1:0] i, j, input [31:0] d, input [3:0] we, output logic [31:0] y, z);
 logic [3:0][3:0][7:0] m; for (genvar b=0;b<4;b++) always_comb begin for (int r=0;r<4;r++) m[r][b] = d[7:0] ^ 8'(r); if (we[b]) m[i][b] = d[b*8 +: 8]; end
 assign y = m[j]; assign z = m[i] ^ m[3-j];
endmodule
