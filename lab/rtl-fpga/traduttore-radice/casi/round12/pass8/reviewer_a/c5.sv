module c5(input clk, input [1:0] i, j, input [31:0] d, input [3:0] we, output logic [31:0] y, z);
 logic [3:0][7:0] m [4]; for (genvar b=0;b<4;b++) always_comb begin m[0][b]=0; m[1][b]=1; m[2][b]=d[7:0]; m[3][b]=d[15:8]; if (we[b]) m[i][b] = d[b*8 +: 8]; end
 assign y = m[j]; assign z = m[i] ^ m[3-j];
endmodule
