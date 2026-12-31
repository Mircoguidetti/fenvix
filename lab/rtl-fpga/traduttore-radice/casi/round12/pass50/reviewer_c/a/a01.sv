// MX/BFP dot product: blocks of 32 mantissas of 8 bits with a shared exponent, package of types, functions, union, accumulate in a wide fixed point
package mx_pkg;
  localparam int LANES = 32;
  typedef enum logic [1:0] {MX8 = 2'd0, MX6 = 2'd1, MX4 = 2'd2, MX_INT = 2'd3} fmt_e;
  typedef struct packed { logic sgn; logic [7:0] exp; logic [22:0] man; } f32_t;
  typedef struct packed { logic signed [7:0] sexp; logic [LANES-1:0][7:0] m; } blk_t;
  typedef union packed { logic [31:0] raw; f32_t f; struct packed {logic signed [15:0] hi, lo;} h; } w32_t;
  typedef struct packed { fmt_e fmt; logic clr, last; logic [5:0] tag; } ctl_t;
  function automatic logic signed [15:0] mul(input logic signed [7:0] a, b, input fmt_e f);
    unique case (f)
      MX8, MX_INT: return a * b;
      MX6: return 16'(signed'(a[5:0])) * 16'(signed'(b[5:0]));
      MX4: begin logic signed [7:0] l, h; l = signed'(a[3:0]) * signed'(b[3:0]); h = signed'(a[7:4]) * signed'(b[7:4]); return 16'(l) + 16'(h); end
    endcase
  endfunction
  function automatic logic [5:0] lzc48(input logic [47:0] v);
    lzc48 = 6'd48;
    for (int i = 0; i < 48; i++) if (v[i]) lzc48 = 6'(47 - i);
  endfunction
  function automatic f32_t pack(input logic signed [47:0] v, input logic signed [9:0] e);
    logic [47:0] mag, n; logic [5:0] z; logic signed [10:0] x; logic g, r, s; logic [24:0] m;
    mag = v < 0 ? -v : v; z = lzc48(mag); n = mag << z; x = 11'(e) + 11'(47) - 11'(z) + 11'sd127;
    {g, r} = n[23:22]; s = |n[21:0]; m = {1'b0, n[47:24]} + 25'(g & (r | s | n[24]));
    if (m[24]) begin x += 1; m >>= 1; end
    if (mag == 0 || x <= 0) return '0;
    if (x >= 255) return '{sgn: v[47], exp: '1, man: '0};
    return '{v[47], x[7:0], m[22:0]};
  endfunction
endpackage
module a01 import mx_pkg::*; (input logic clk, rst_n, input logic vld, input ctl_t ctl, input blk_t a, b, output w32_t y, output logic yv, output logic [5:0] yt);
  logic signed [15:0] p [LANES]; logic signed [20:0] sum; logic v1, v2, v3; ctl_t c1, c2, c3; logic signed [8:0] e1, e2; logic signed [47:0] acc; logic signed [8:0] eacc; logic signed [20:0] s2;
  always_ff @(posedge clk) begin
    foreach (p[i]) if (vld) p[i] <= mul(a.m[i], b.m[i], ctl.fmt);
    if (vld) begin c1 <= ctl; e1 <= 9'(a.sexp) + 9'(b.sexp); end
    if (v1) begin s2 <= sum; c2 <= c1; e2 <= e1; end
  end
  always_comb begin sum = '0; for (int i = 0; i < LANES; i++) sum += 21'(p[i]); end
  logic signed [9:0] d; logic signed [47:0] x, k;
  always_comb begin
    d = 10'(e2) - 10'(eacc);
    if (c2.clr) begin x = 48'(s2); k = '0; end
    else if (d >= 0) begin x = 48'(s2) <<< ((d > 20) ? 5'd20 : d[4:0]); k = acc; end
    else begin x = 48'(s2); k = acc >>> ((d < -47) ? 6'd47 : 6'(-d)); end
  end
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin {v1, v2, v3} <= '0; acc <= '0; eacc <= '0; c3 <= '0; yv <= 0; yt <= '0; y.raw <= '0; end
    else begin
      v1 <= vld; v2 <= v1; v3 <= v2 && c2.last;
      if (v2) begin acc <= x + k; c3 <= c2; if (c2.clr) eacc <= e2; else if (d < 0) eacc <= e2; end
      yv <= v3; if (v3) begin yt <= c3.tag; if (c3.fmt == MX_INT) y.h <= '{hi: acc[31:16], lo: acc[15:0]}; else y.f <= pack(acc, 10'(eacc)); end
    end
endmodule
