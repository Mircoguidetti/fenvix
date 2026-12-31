module mac #(parameter int A = 8, B = 8, C = 24, parameter bit SAT = 1) (input logic clk, en, clr, input logic signed [A-1:0] a, input logic signed [B-1:0] b, output logic signed [C-1:0] y, output logic ovf);
  logic signed [A+B-1:0] p; logic signed [C:0] s; wire signed [C-1:0] base = clr ? '0 : y; assign s = {base[C-1], base} + (C+1)'(p); wire o = s[C] ^ s[C-1];
  always_ff @(posedge clk) if (en) begin p <= a * b; y <= SAT && o ? {s[C], {(C-1){~s[C]}}} : s[C-1:0]; ovf <= (ovf & ~clr) | o; end endmodule
module t #(parameter N = 6) (input logic clk, en, clr, input logic [N-1:0][7:0] a, b, output logic [N-1:0][15:0] y, output logic [N-1:0] o, output logic signed [31:0] tot, output logic [7:0] r8, input logic [3:0] sh, input logic rs);
  logic signed [15:0] yy [N]; mac #(.A(8), .B(8), .C(16)) u [N-1:0] (.clk, .en, .clr, .a, .b, .y, .ovf(o)); always_comb foreach (yy[i]) yy[i] = y[i];
  function automatic logic signed [7:0] rsat(input logic signed [31:0] v, input logic [3:0] s, input logic round); logic signed [32:0] t; t = 33'(v) + (round && s != 0 ? 33'sd1 <<< (s - 1) : 33'sd0); t = t >>> s; if (t > 127) rsat = 127; else if (t < -128) rsat = -128; else rsat = t[7:0]; endfunction
  always_ff @(posedge clk) begin automatic int s = 0; foreach (yy[i]) s += yy[i]; tot <= s; r8 <= rsat(tot, sh, rs); end
endmodule
