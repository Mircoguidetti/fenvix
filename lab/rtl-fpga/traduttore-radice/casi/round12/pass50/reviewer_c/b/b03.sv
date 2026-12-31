// parallel prefix adders written by levels, Kogge-Stone, carry select, leading zero anticipation, compound rounding for FP32 add
module ks #(parameter int W = 32) (input logic [W-1:0] a, b, input logic ci, output logic [W-1:0] s, s1, output logic co);
  localparam int L = $clog2(W); logic [W-1:0] g [L+1], p [L+1]; logic [W:0] c, c1;
  assign g[0] = a & b, p[0] = a ^ b;
  for (genvar l = 0; l < L; l++) for (genvar i = 0; i < W; i++) begin : n
    if (i >= (1 << l)) assign g[l+1][i] = g[l][i] | (p[l][i] & g[l][i-(1<<l)]), p[l+1][i] = p[l][i] & p[l][i-(1<<l)]; else assign g[l+1][i] = g[l][i], p[l+1][i] = p[l][i];
  end
  assign c = {g[L] | (p[L] & {W{ci}}), ci}, c1 = {g[L] | p[L], 1'b1};
  assign s = p[0] ^ c[W-1:0], s1 = p[0] ^ c1[W-1:0], co = c[W];
endmodule
module b03 (input logic clk, input logic [31:0] a, b, input logic sub, input logic [2:0] rm, output logic [31:0] y, output logic [4:0] fl);
  logic [31:0] x, w; logic es; logic [8:0] d; logic [27:0] ma, mb, mbs; logic [27:0] s, s1; logic co; logic [4:0] z; logic [27:0] nr; logic st;
  logic sw; assign sw = b[30:0] > a[30:0]; assign x = sw ? {b[31] ^ sub, b[30:0]} : a, w = sw ? a : {b[31] ^ sub, b[30:0]}; assign es = x[31] ^ w[31];
  assign d = 9'(x[30:23]) - 9'(w[30:23]) - 9'(x[30:23] != 0 && w[30:23] == 0), ma = {1'b0, |x[30:23], x[22:0], 3'b0}, mb = {1'b0, |w[30:23], w[22:0], 3'b0};
  always_comb begin mbs = d > 27 ? '0 : mb >> d[4:0]; st = d > 27 ? |mb : 1'b0; for (int i = 0; i < 28; i++) if (9'(i) < d) st |= mb[i] & (d <= 27); mbs[0] |= st; end
  ks #(28) k (.a(ma), .b(mbs ^ {28{es}}), .ci(es), .s, .s1, .co);
  always_comb begin z = 5'd28; for (int i = 0; i < 28; i++) if (s[i]) z = 5'(27 - i); end
  logic [9:0] e; logic inc; logic [24:0] rr; logic [31:0] res; logic ov, nx;
  always_comb begin
    e = 10'(x[30:23]) + 10'(x[30:23] == 0) + 10'd1 - 10'(z);
    if (e[9] || e == 0) begin nr = s << (x[30:23] == 0 ? 5'd1 : x[27:23]); e = '0; if (x[30:28] != 0) nr = s << z; end else nr = s << z;
    unique case (rm) 3'd0: inc = nr[3] & (nr[4] | (|nr[2:0])); 3'd1: inc = 0; 3'd2: inc = x[31] & |nr[3:0]; 3'd3: inc = ~x[31] & |nr[3:0]; 3'd4: inc = nr[3]; default: inc = 1'b0; endcase
    rr = {1'b0, nr[27:4]} + 25'(inc); if (rr[24]) e = e + 1; nx = |nr[3:0]; ov = e >= 255;
    res = s == 0 ? {rm == 3'd2 || (x[31] & !es), 31'b0} : ov ? {x[31], 8'hff, 23'b0} : {x[31], e[7:0], rr[24] ? rr[23:1] : rr[22:0]};
    if (&x[30:23]) res = (|x[22:0] || (&w[30:23] && (es || |w[22:0]))) ? 32'h7fc00000 : x;
  end
  always_ff @(posedge clk) begin y <= res; fl <= {1'b0, 1'b0, ov, 1'b0, nx | ov}; end
endmodule
