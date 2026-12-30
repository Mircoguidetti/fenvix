module g5022_0(input logic ck, rn, rp, input logic [31:0] i, input logic [4:0] s, output logic [31:0] o); always_comb begin o = i; for (int k = 0; k < 5; k++) if (s[k]) for (int j = 0; j < (1 << k); j++) o = 32'({o, o} >> 1); end endmodule
module g5022_1(input logic ck, rn, rp, input logic [127:0] i, output logic [7:0] n, output logic [127:0] s); always_comb begin n = 8'(128); for (int k = 0; k < 128; k++) if (i[k]) n = 8'(127 - k); end assign s = i << n; endmodule
module g5022_2(input logic ck, rn, rp, input logic pu, po, input logic [11:0] i, output logic [11:0] o, output logic f, e); logic [15:0][11:0] m; logic [3:0] w, q; logic [4:0] n; assign f = n == 16, e = n == 0; wire a = pu & (~f | po), b = po & ~e; assign o = m[q];
 always @(posedge ck) if (rp & ~rn) begin w <= 0; q <= 0; n <= 0; end else begin if (a) w <= w == 15 ? '0 : w + 1'b1; if (b) q <= q == 15 ? '0 : q + 1'b1; n <= n + 5'(a) - 5'(b); end always_ff @(posedge ck) if (a) m[w] <= i; endmodule
module g5022(input logic clk, rn, rp, input logic [39:0] d, input logic [8:0] e, output logic [31:0] o_n0_o, output logic [7:0] o_n1_n, output logic [127:0] o_n1_s, output logic [11:0] o_n2_o, output logic [0:0] o_n2_f, output logic [0:0] o_n2_e);
  logic [31:0] n0_o; g5022_0 u0(.ck(clk), .rn(rn), .rp(rp), .i(d[5 +: 32]), .s(d[18 +: 5]), .o(n0_o));
  logic [7:0] n1_n; logic [127:0] n1_s; g5022_1 u1(.ck(clk), .rn(rn), .rp(rp), .i(128'({4{d}})), .n(n1_n), .s(n1_s));
  logic [11:0] n2_o; logic [0:0] n2_f; logic [0:0] n2_e; g5022_2 u2(.ck(clk), .rn(rn), .rp(rp), .pu(e[3:3]), .po(n1_n[5 +: 1]), .i(n0_o[13 +: 12]), .o(n2_o), .f(n2_f), .e(n2_e));
  assign o_n0_o = n0_o;
  assign o_n1_n = n1_n;
  assign o_n1_s = n1_s;
  assign o_n2_o = n2_o;
  assign o_n2_f = n2_f;
  assign o_n2_e = n2_e;
endmodule
