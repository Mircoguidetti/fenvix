//C a02 clk=2
package fp_pkg;
  typedef struct packed { logic s; logic [7:0] e; logic [6:0] m; } bf16_t;
  typedef struct packed { logic s; logic [7:0] e; logic [22:0] m; } fp32_t;
  function automatic logic [5:0] lzc(input logic [47:0] x); lzc = 6'd48; for (int i = 0; i < 48; i++) if (x[i]) lzc = 6'(47 - i); endfunction
endpackage
module fma import fp_pkg::*; (input logic clk, en, input bf16_t a, b, input fp32_t c, output fp32_t z, output logic nan_o, inf_o);
  logic ps; logic signed [9:0] pe_; logic [15:0] pm; logic za, zb, zc;
  assign za = a.e == 0, zb = b.e == 0, zc = c.e == 0;
  assign ps = a.s ^ b.s; assign pe_ = signed'({2'b0, a.e}) + signed'({2'b0, b.e}) - 10'sd127;
  assign pm = (za | zb) ? '0 : {1'b1, a.m} * {1'b1, b.m};
  logic s1_ps, s1_cs, s1_v; logic signed [9:0] s1_e; logic [47:0] s1_x, s1_y; logic s1_nan, s1_inf; logic s1_infs;
  logic signed [10:0] d; logic [47:0] px, cx;
  assign px = {2'b0, pm, 30'b0}; assign cx = zc ? '0 : {3'b001, c.m, 22'b0};
  assign d = (za | zb) ? -11'sd512 : 11'(pe_) - 11'(signed'({2'b0, c.e}));
  function automatic logic [47:0] sticky_shr(input logic [47:0] v, input logic [10:0] n);
    logic [47:0] r; logic st;
    if (n >= 48) return {47'b0, |v};
    r = v >> n; st = |(v & ((48'd1 << n) - 48'd1)); return {r[47:1], r[0] | st};
  endfunction
  always_ff @(posedge clk) if (en) begin
    s1_ps <= ps; s1_cs <= c.s;
    if (d >= 0) begin s1_e <= pe_; s1_x <= px; s1_y <= sticky_shr(cx, d); end
    else begin s1_e <= signed'({2'b0, c.e}); s1_x <= sticky_shr(px, -d); s1_y <= cx; end
    s1_nan <= (&a.e & |a.m) | (&b.e & |b.m) | (&c.e & |c.m) | (&a.e & zb) | (&b.e & za) | ((&a.e | &b.e) & &c.e & (ps ^ c.s));
    s1_inf <= &a.e | &b.e | &c.e; s1_infs <= (&a.e | &b.e) ? ps : c.s;
  end
  logic [48:0] sum; logic rs; logic [5:0] lz; logic [47:0] nm; logic signed [10:0] ne; logic g, r, t; logic [23:0] rm; logic s2_z;
  always_comb begin
    if (s1_ps == s1_cs) begin sum = {1'b0, s1_x} + {1'b0, s1_y}; rs = s1_ps; end
    else if (s1_x >= s1_y) begin sum = s1_x - s1_y; rs = s1_ps; end
    else begin sum = s1_y - s1_x; rs = s1_cs; end
    lz = lzc(sum[47:0]); nm = sum[47:0] << lz; ne = 11'(s1_e) + 11'sd2 - signed'({5'b0, lz});
    g = nm[23]; r = nm[22]; t = |nm[21:0]; rm = {1'b0, nm[46:24]} + 24'(g & (r | t | nm[24]));
    if (rm[23]) ne++;
    s2_z = sum == 0;
  end
  always_ff @(posedge clk) if (en) begin
    nan_o <= s1_nan; inf_o <= ~s1_nan & (s1_inf | ne >= 255);
    if (s1_nan) z <= {1'b0, 8'hff, 23'h400000};
    else if (s1_inf) z <= {s1_infs, 8'hff, 23'h0};
    else if (s2_z || ne <= 0) z <= {rs & ~s2_z, 31'b0};
    else if (ne >= 255) z <= {rs, 8'hff, 23'b0};
    else z <= {rs, ne[7:0], rm[22:0]};
  end
endmodule
module a02 import fp_pkg::*; #(parameter N = 64)(input logic clk, en, input bf16_t [N-1:0] a, b, input logic clr, output fp32_t [N-1:0] z, output logic [N-1:0] nan, inf);
  for (genvar i = 0; i < N; i++) begin : g fma u(.clk, .en, .a(a[i]), .b(b[i]), .c(clr ? fp32_t'(0) : z[i]), .z(z[i]), .nan_o(nan[i]), .inf_o(inf[i])); end
endmodule
