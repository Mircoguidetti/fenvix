package fx; function automatic logic signed [31:0] mac(input logic signed [31:0] s, input logic signed [7:0] x, y); logic signed [32:0] t; t = s + x*y; if (t > 33'sd2147483647) return 32'sh7fffffff; if (t < -33'sd2147483648) return 32'sh80000000; return t[31:0]; endfunction endpackage
module gu #(parameter N=64)(input clk, rst, en, clr, input signed [7:0] a [N], w [N], input [5:0] r, c, output logic signed [31:0] y); // unpacked arrays
 logic signed [31:0] s [N][N]; logic signed [7:0] h [N][N], v [N][N];
 always_ff @(posedge clk) for (int i=0;i<N;i++) for (int j=0;j<N;j++) if (rst) begin s[i][j] <= 0; h[i][j] <= 0; v[i][j] <= 0; end else if (en) begin h[i][j] <= j==0 ? a[i] : h[i][j-1]; v[i][j] <= i==0 ? w[j] : v[i-1][j]; if (clr) s[i][j] <= 0; else s[i][j] <= fx::mac(s[i][j], h[i][j], v[i][j]); end
 assign y = s[r][c]; endmodule
module gp #(parameter N=64)(input clk, rst, en, clr, input [N-1:0][7:0] a, w, input [5:0] r, c, output logic signed [31:0] y); // packed
 logic [N-1:0][N-1:0][31:0] s; logic [N-1:0][N-1:0][7:0] h, v;
 always_ff @(posedge clk) for (int i=0;i<N;i++) for (int j=0;j<N;j++) if (rst) begin s[i][j] <= 0; h[i][j] <= 0; v[i][j] <= 0; end else if (en) begin h[i][j] <= j==0 ? a[i] : h[i][(j+N-1)%N]; v[i][j] <= i==0 ? w[j] : v[(i+N-1)%N][j]; if (clr) s[i][j] <= 0; else s[i][j] <= fx::mac(s[i][j], h[i][j], v[i][j]); end
 assign y = s[r][c]; endmodule
module gu32(input clk, rst, en, clr, input signed [7:0] a [32], w [32], input [5:0] r, c, output logic signed [31:0] y); gu #(32) u(.*); endmodule
module gp32(input clk, rst, en, clr, input [31:0][7:0] a, w, input [5:0] r, c, output logic signed [31:0] y); gp #(32) u(.*); endmodule
module gu16(input clk, rst, en, clr, input signed [7:0] a [16], w [16], input [5:0] r, c, output logic signed [31:0] y); gu #(16) u(.*); endmodule
module gp16(input clk, rst, en, clr, input [15:0][7:0] a, w, input [5:0] r, c, output logic signed [31:0] y); gp #(16) u(.*); endmodule
