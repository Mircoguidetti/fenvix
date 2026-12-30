package fx; function automatic logic signed [31:0] mac(input logic signed [31:0] s, input logic signed [7:0] x, y); logic signed [32:0] t; t = s + x*y; if (t > 33'sd2147483647) return 32'sh7fffffff; if (t < -33'sd2147483648) return 32'sh80000000; return t[31:0]; endfunction endpackage
// the next state of a grid of saturating accumulators, in two processes; unpacked arrays
module nu #(parameter N=32)(input clk, rst, en, clr, ld, input [7:0] a [N], w [N], input [5:0] r, c, output logic signed [31:0] y);
 logic signed [31:0] s [N][N], ns [N][N]; logic signed [7:0] h [N][N], v [N][N];
 always_comb for (int i=0;i<N;i++) for (int j=0;j<N;j++) begin ns[i][j] = s[i][j]; if (clr) ns[i][j] = 0; else if (en) begin if (ld) ns[i][j] = i==0 ? 0 : s[i-1][j]; else ns[i][j] = fx::mac(s[i][j], h[i][j], v[i][j]); end end
 always_ff @(posedge clk) if (rst) s <= '{default:0}; else s <= ns;
 always_ff @(posedge clk) for (int i=0;i<N;i++) for (int j=0;j<N;j++) begin h[i][j] <= j==0 ? a[i] : h[i][j-1]; v[i][j] <= i==0 ? w[j] : v[i-1][j]; end
 assign y = s[r][c]; endmodule
module np #(parameter N=32)(input clk, rst, en, clr, ld, input [N-1:0][7:0] a, w, input [5:0] r, c, output logic signed [31:0] y); // packed
 logic [N-1:0][N-1:0][31:0] s, ns; logic [N-1:0][N-1:0][7:0] h, v;
 always_comb for (int i=0;i<N;i++) for (int j=0;j<N;j++) begin ns[i][j] = s[i][j]; if (clr) ns[i][j] = 0; else if (en) begin if (ld) ns[i][j] = i==0 ? 0 : s[(i+N-1)%N][j]; else ns[i][j] = fx::mac(s[i][j], h[i][j], v[i][j]); end end
 always_ff @(posedge clk) if (rst) s <= '0; else s <= ns;
 always_ff @(posedge clk) for (int i=0;i<N;i++) for (int j=0;j<N;j++) begin h[i][j] <= j==0 ? a[i] : h[i][(j+N-1)%N]; v[i][j] <= i==0 ? w[j] : v[(i+N-1)%N][j]; end
 assign y = s[r][c]; endmodule
