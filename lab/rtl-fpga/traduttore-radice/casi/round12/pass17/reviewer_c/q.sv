//--- q1
module t(input [31:0] a, output logic [7:0] y); logic [7:0] s [2][4]; always_comb begin for (int i = 0; i < 4; i++) s[0][i] = a[8*i +: 8]; for (int i = 0; i < 4; i++) s[1][i] = 0; for (int i = 0; i < 2; i++) s[1][i] = s[0][2*i] + s[0][2*i+1]; y = s[1][0] ^ s[1][1]; end endmodule
//--- q2
module t(input [31:0] a, output logic [7:0] y); logic [7:0] s [3][4]; always_comb begin for (int i = 0; i < 4; i++) s[0][i] = a[8*i +: 8]; for (int l = 0; l < 2; l++) for (int i = 0; i < (2 >> l); i++) s[l+1][i] = s[l][2*i] + s[l][2*i+1]; y = s[2][0]; end endmodule
//--- q3
module t(input [31:0] a, output logic [7:0] y); logic [7:0] p [4], s [2][4]; always_comb begin for (int i = 0; i < 4; i++) p[i] = a[8*i +: 8]; s[0] = p; for (int i = 0; i < 4; i++) s[1][i] = s[0][i] + 1; y = s[1][0] ^ s[1][3]; end endmodule
//--- q4
module t(input [7:0] a, output logic [7:0] y); logic [7:0] s [2][2]; always_comb begin s[0] = '{a, ~a}; s[1][0] = s[0][0] + s[0][1]; s[1][1] = s[0][1]; y = s[1][0] ^ s[1][1]; end endmodule
//--- q5
module t(input [7:0] a, input [1:0] i, output logic [7:0] y); logic [7:0] s [4], q [4]; always_comb begin s = '{default: 0}; s[i] = a; q = s; y = q[0] ^ q[2] ^ s[3]; end endmodule
//--- q6
module t(input [7:0] a, input [1:0] i, output logic [7:0] y); logic [7:0] s [4], q [4]; always_comb begin s[0:1] = '{a, ~a}; s[2] = s[0]; s[3] = s[1]; y = s[i]; end endmodule
//--- q7
module t(input [7:0] a, input [1:0] i, output logic [7:0] y); logic [7:0] s [4]; always_comb begin s[0][3:0] = a[3:0]; s[0][7:4] = a[7:4]; s[1] = s[0] + 1; s[2] = 0; s[3] = 0; y = s[1]; end endmodule
//--- q8
module t(input [7:0] a, input [1:0] i, output logic [7:0] y); logic [7:0] s [4]; always_comb begin for (int k = 0; k < 4; k++) s[k] = 0; s[i] = a; s[i] = s[i] + 1; y = s[0]; end endmodule
