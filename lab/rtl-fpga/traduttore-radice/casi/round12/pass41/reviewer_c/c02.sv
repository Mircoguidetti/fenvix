// fp16 fused-ish multiplier + adder by hand, two pipeline stages, bf16 convert
module lzc #(parameter W = 24) (input logic [W-1:0] x, output logic [$clog2(W+1)-1:0] n);
  always_comb begin n = W; for (int i = 0; i < W; i++) if (x[i]) n = W - 1 - i; end
endmodule
module fp16_mac (input logic clk, rst, en, input logic [15:0] a, b, c, output logic [15:0] y, output logic [4:0] flags, output logic [15:0] bf);
  typedef struct packed { logic s; logic [4:0] e; logic [9:0] m; } fp16_t;
  fp16_t fa, fb, fc; assign {fa, fb, fc} = {a, b, c};
  wire a_nan = &fa.e && |fa.m, b_nan = &fb.e && |fb.m, c_nan = &fc.e && |fc.m;
  wire a_inf = &fa.e && ~|fa.m, b_inf = &fb.e && ~|fb.m, c_inf = &fc.e && ~|fc.m;
  wire a_zero = ~|a[14:0], b_zero = ~|b[14:0];
  logic s1_v, s1_s, s1_cs, s1_nan, s1_inf, s1_infs; logic [21:0] s1_p; logic signed [7:0] s1_e; logic [10:0] s1_cm; logic signed [7:0] s1_ce;
  wire [10:0] ma = {|fa.e, fa.m}, mb = {|fb.e, fb.m}, mc = {|fc.e, fc.m};
  always_ff @(posedge clk) begin
    if (rst) s1_v <= 0;
    else if (en) begin
      s1_v <= 1; s1_s <= fa.s ^ fb.s; s1_cs <= fc.s; s1_p <= ma * mb;
      s1_e <= $signed({3'b0, fa.e}) + $signed({3'b0, fb.e}) - 8'sd15 + 8'(fa.e == 0) + 8'(fb.e == 0);
      s1_cm <= mc; s1_ce <= $signed({3'b0, fc.e}) + (fc.e == 0 ? 8'sd1 : 8'sd0);
      s1_nan <= a_nan | b_nan | c_nan | (a_inf & b_zero) | (b_inf & a_zero) | ((a_inf | b_inf) & c_inf & (fa.s ^ fb.s ^ fc.s));
      s1_inf <= a_inf | b_inf | c_inf; s1_infs <= c_inf ? fc.s : fa.s ^ fb.s;
    end
  end
  logic signed [7:0] d; logic [35:0] big_, sml, sum; logic sbig; logic signed [8:0] ex; logic [5:0] lz; logic [35:0] nrm; logic guard, sticky; logic [10:0] rnd; logic signed [8:0] ef; logic sy;
  always_comb begin
    d = s1_e - s1_ce; sticky = 0;
    if (d >= 0) begin big_ = {1'b0, s1_p, 13'b0}; sml = {2'b0, s1_cm, 23'b0}; ex = s1_e; sbig = s1_s;
      if (d > 35) begin sticky = |sml; sml = 0; end else begin for (int i = 0; i < 36; i++) if (i < d) sticky |= sml[i]; sml = sml >> d; end end
    else begin big_ = {2'b0, s1_cm, 23'b0}; sml = {1'b0, s1_p, 13'b0}; ex = s1_ce; sbig = s1_cs;
      if (-d > 35) begin sticky = |sml; sml = 0; end else begin for (int i = 0; i < 36; i++) if (i < -d) sticky |= sml[i]; sml = sml >> -d; end end
    sy = sbig;
    if (s1_s == s1_cs) sum = big_ + sml; else begin sum = big_ - sml - 36'(sticky); if (big_ < sml) begin sum = sml - big_; sy = ~sbig; end end
  end
  lzc #(36) u_lz (.x(sum), .n(lz));
  always_comb begin
    nrm = sum << lz; ef = ex + 2 - $signed({3'b0, lz});
    if (ef <= 0) begin nrm = nrm >> (1 - ef); ef = 0; end
    guard = nrm[24]; rnd = {1'b0, nrm[34:25]} + 11'(guard & (nrm[25] | |nrm[23:0] | sticky));
    if (rnd[10]) ef = ef + 1;
  end
  always_ff @(posedge clk or posedge rst)
    if (rst) begin y <= 0; flags <= 0; end
    else if (s1_v) begin
      flags <= {s1_nan, s1_inf, ef >= 31, ~|sum, sticky};
      if (s1_nan) y <= 16'h7e00; else if (s1_inf) y <= {s1_infs, 5'h1f, 10'h0};
      else if (~|sum) y <= {s1_s & s1_cs, 15'h0};
      else if (ef >= 31) y <= {sy, 5'h1f, 10'h0};
      else y <= {sy, ef[4:0], rnd[9:0]};
    end
  assign bf = {y[15], y[14:10] == 0 ? 8'd0 : y[14:10] == 31 ? 8'hff : 8'(y[14:10]) + 8'd112, y[9:3]};
endmodule
