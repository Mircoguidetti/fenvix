module q11(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 logic [7:0] f [4][2]; always_ff @(posedge clk) begin for (int i=0;i<4;i++) begin f[i][0][3:0] <= a[4*i +: 4]; f[i][0][7:4] <= f[i][1][3:0]; f[i][1] <= f[(i+1)%4][0]; end if (en) f[p][q[0]][7:4] <= f[q][0][3:0]; end assign y = f[s][0]; assign z = f[s][1];
endmodule
