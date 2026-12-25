//--- r1
module t(input [3:0] a, b, output logic [3:0] y, z); logic [3:0] n [2]; always_comb begin n[0] = a; n[0] = b; y = n[1]; n[1] = a; end assign z = n[1]; endmodule
//--- r2
module t(input [3:0] a, b, output logic [3:0] y, z); logic [3:0] n [2]; always_comb begin n[0] = a; y = n[1]; n[1] = a; end assign z = n[1]; endmodule
//--- r3
module t(input [3:0] a, b, output logic [3:0] y, z); logic [3:0] n [2]; always_comb begin n[0][1:0] = a; n[0][3:2] = b; y = n[1]; n[1] = a; end assign z = n[1]; endmodule
//--- r4
module t(input [3:0] a, b, input i, output logic [3:0] y, z); logic [3:0] n [2]; always_comb begin n[0][1:0] = a; n[0][3:2] = b; y = n[i]; n[1] = a; end assign z = n[1]; endmodule
//--- r5
module t(input [3:0] a, b, input i, output logic [3:0] y, z); logic [3:0] n [2]; always_comb begin y = n[i]; n[0] = b; n[1] = a; end assign z = n[1]; endmodule
//--- r6
module t(input [3:0] a, b, input i, output logic [3:0] y, z); logic [3:0] n [2][2]; always_comb begin n[0][0] = a; n[0][0] = b; n[1][0] = b; n[1][1] = a; y = n[0][1]; n[0][1] = a ^ b; end assign z = n[0][1]; endmodule
//--- r7
module t(input [3:0] a, b, input i, output logic [3:0] y, z); logic [3:0] n [2]; always_comb begin n[0] = a; if (i) n[0] = b; y = n[1] + n[0]; n[1] = a; end assign z = n[1]; endmodule
//--- r8
module t(input [3:0] a, b, input i, output logic [3:0] y, z); logic [3:0] n [2], w [2]; always_comb begin n[0] = a; w = n; y = w[1]; n[1] = a; end assign z = n[1]; endmodule
//--- r9
module t(input [3:0] a, b, input i, output logic [3:0] y, z); logic [3:0] n [2], w [2]; always_comb begin w = n; y = w[1]; n[0] = b; n[1] = a; end assign z = n[1]; endmodule
//--- r10
module t(input [3:0] a, b, input i, output logic [3:0] y, z); logic [3:0] n [2]; always_comb begin y = 0; foreach (n[k]) y = y ^ n[k]; n[0] = b; n[1] = a; end assign z = n[1]; endmodule
//--- r11
module t(input [3:0] a, b, input i, output logic y, output logic [3:0] z); logic [3:0] n [2]; always_comb begin y = a inside {n}; n[0] = b; n[1] = a ^ 1; end assign z = n[1]; endmodule
//--- r12
module t(input [3:0] a, b, input i, output logic y, output logic [3:0] z); logic [3:0] n [2], m [2]; always_comb begin y = m == n; n[0] = b; n[1] = a ^ 1; end assign z = n[1]; assign m[0] = a; assign m[1] = b; endmodule
