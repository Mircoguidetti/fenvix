package qpkg;
  parameter int LANES = 64;
  typedef enum logic [1:0] {RND_TRUNC, RND_HALF_UP, RND_HALF_EVEN, RND_ZERO} rnd_e;
  typedef struct packed { logic signed [7:0] zp; logic [4:0] shift; logic signed [15:0] mult; rnd_e rnd; } qparam_t;
  function automatic logic signed [47:0] rshift_round(input logic signed [47:0] x, input logic [4:0] sh, input rnd_e m);
    logic signed [47:0] half, base; logic [47:0] rem, mask;
    if (sh == 0) return x;
    half = 48'sd1 <<< (sh - 5'd1);
    mask = (48'd1 << sh) - 48'd1;
    rem = x & mask;
    base = x >>> sh;
    unique case (m)
      RND_TRUNC: return base;
      RND_HALF_UP: return (x + half) >>> sh;
      RND_HALF_EVEN: return (rem > half || (rem == half && base[0])) ? base + 48'sd1 : base;
      RND_ZERO: return (x < 0 && rem != 0) ? base + 48'sd1 : base;
    endcase
  endfunction
  function automatic logic signed [7:0] sat8(input logic signed [47:0] x);
    if (x > 48'sd127) return 8'sd127;
    else if (x < -48'sd128) return -8'sd128;
    return x[7:0];
  endfunction
endpackage
module a01 import qpkg::*; #(parameter int N = LANES) (
  input logic clk, rst_n, in_valid, input qparam_t cfg, input logic cfg_we,
  input logic signed [N-1:0][31:0] acc, output logic out_valid, input logic out_ready, output logic in_ready,
  output logic signed [N-1:0][7:0] q, output logic [$clog2(N+1)-1:0] n_sat);
  qparam_t r; logic v1, v2; logic signed [47:0] p [N]; logic [N-1:0] s;
  wire adv2 = !v2 || out_ready; wire adv1 = !v1 || adv2;
  assign in_ready = adv1; assign out_valid = v2;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin r <= '{zp: 0, shift: 5'd1, mult: 16'sd1, rnd: RND_TRUNC}; v1 <= 0; v2 <= 0; end
    else begin if (cfg_we) r <= cfg; if (adv1) v1 <= in_valid; if (adv2) v2 <= v1; end
  always_ff @(posedge clk) begin
    if (adv1 && in_valid) for (int i = 0; i < N; i++) p[i] <= $signed(acc[i]) * r.mult;
    if (adv2 && v1) for (int i = 0; i < N; i++) begin
      automatic logic signed [47:0] t = rshift_round(p[i], r.shift, r.rnd) + r.zp;
      q[i] <= sat8(t); s[i] <= t > 127 || t < -128;
    end
  end
  always_comb begin n_sat = '0; foreach (s[i]) n_sat += s[i]; end
endmodule
