// systolic multiply accumulate with valid pipeline as unpacked 2D arrays, generate borders, signed parameters
module v33_pe #(parameter A=8)(input logic clk, en, clr, input logic signed [A-1:0] x, y, output logic signed [A-1:0] xo, yo, output logic signed [2*A+3:0] s);
  always_ff @(posedge clk) if (en) begin xo <= x; yo <= y; s <= clr ? (2*A+4)'(x * y) : s + x * y; end endmodule
module v33 #(parameter R=3, C=4)(input logic clk, en, clr, input logic signed [7:0] x [R], y [C], input logic [1:0] r, c, output logic signed [19:0] o, output logic signed [21:0] sum);
  logic signed [7:0] h [R][C+1], v [R+1][C]; logic signed [19:0] s [R][C]; logic [R+C-2:0] cl; always_ff @(posedge clk) if (en) cl <= {cl[R+C-3:0], clr};
  for (genvar i=0;i<R;i++) begin : a assign h[i][0] = x[i]; for (genvar j=0;j<C;j++) begin : b if (i == 0) assign v[0][j] = y[j]; v33_pe #(8) p(.clk, .en, .clr(cl[i+j]), .x(h[i][j]), .y(v[i][j]), .xo(h[i][j+1]), .yo(v[i+1][j]), .s(s[i][j])); end end
  always_ff @(posedge clk) begin o <= r < R ? s[r][c] : '0; sum <= 0; for (int i=0;i<R;i++) if (i[1:0] == r) sum <= 22'(s[i][0]) + s[i][1] + s[i][2] + s[i][3]; end
endmodule
