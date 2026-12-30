module v1(input [31:0] x, input [7:0] s, output logic [7:0] y); // two processes on a masked column
 logic [3:0][3:0] g; for (genvar k = 0; k < 4; k++) always_comb begin for (int n = 0; n < 4; n++) g[n][k] = 0; if (x[k]) g[(s[k +: 2] + 1) % 4][k] = 1; end assign y = g[1] ^ g[2] ^ {g[3], g[0]}; endmodule
module v2(input clk, input [31:0] x, input [7:0] s, output logic [15:0] y); // mask not contiguous
 for (genvar k = 0; k < 2; k++) always_ff @(posedge clk) if (x[k]) y[(s[3:0] & 4'd10) + k] <= x[k+8]; endmodule
module v3(input clk, input [31:0] x, input [7:0] s, output logic [15:0] y); // these two do meet
 for (genvar k = 0; k < 2; k++) always_ff @(posedge clk) if (x[k]) y[(s[3:0] & 4'd13) + k] <= x[k+8]; endmodule
module v4(input clk, input [31:0] x, input [7:0] s, output logic [15:0] y);
 for (genvar k = 0; k < 4; k++) always_ff @(posedge clk) if (x[k]) y[((s[3:0] & 4'd12) | k)] <= x[k+8]; endmodule
module v5(input clk, input [31:0] x, input [7:0] s, output logic [15:0] y); // wraps
 for (genvar k = 0; k < 4; k++) always_ff @(posedge clk) if (x[k]) y[4'((s[3:0] & 4'd12) + 4'd14 + k)] <= x[k+8]; endmodule
module v6(input [31:0] x, input [1:0] p, output logic [7:0] y); // write of fields then return in a function used under an if
 function automatic [7:0] f(input [31:0] x, input [1:0] p); logic [7:0] t [4]; for (int i = 0; i < 4; i++) begin t[i][3:0] = x[8*i +: 4]; if (i == p) t[i][7:4] = 0; else t[i][7:4] = x[8*i+4 +: 4]; end if (x[0]) begin if (x[1]) return t[p]; end else return t[p+1] + 1; t[p][0] = 1; return t[x[3:2]]; endfunction
 always_comb begin y = 0; if (x[31]) y = f(x, p); end endmodule
module v7(input [31:0] x, input [1:0] p, q, output logic [7:0] y, output logic [31:0] z); // a write past the last word, constant and moving
 logic [7:0] t [3]; always_comb begin for (int i = 0; i < 4; i++) begin t[i][7:4] = x[8*i +: 4]; t[i][3:0] = x[8*i+4 +: 4]; end t[p] = t[q] + 1; y = t[q]; z = {t[2], t[1], t[0]}; end endmodule
module v8(input [31:0] x, input [1:0] p, q, output logic [7:0] y, output logic [31:0] z); // mixed order: a moving write between the fields
 logic [7:0] t [4]; always_comb begin for (int i = 0; i < 4; i++) t[i][7:4] = x[8*i +: 4]; t[0][3:0] = 1; t[1][3:0] = 2; t[2][3:0] = 3; t[3][3:0] = 5; t[p][5:2] = x[3:0]; for (int i = 3; i >= 0; i--) if (x[i]) t[i][3:0] = 4'(i); else t[i][3:0] = x[i+4 +: 4]; t[p] = t[q] + 1; y = t[q]; z = {t[3], t[2], t[1], t[0]}; end endmodule
