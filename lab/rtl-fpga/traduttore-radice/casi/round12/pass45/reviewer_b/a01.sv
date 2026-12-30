// LZC + fp add bf16
module a01(input clk, input rst_n, input vld, input [15:0] a, b, output logic [15:0] y, output logic ov);
 typedef struct packed {logic s; logic [7:0] e; logic [6:0] m;} bf_t;
 bf_t fa, fb, hi, lo; logic [10:0] mh, ml; logic [11:0] sum; logic [3:0] lz; logic [7:0] d; logic sticky; bf_t r;
 assign fa = a, fb = b;
 always_comb begin
  if (a[14:0] >= b[14:0]) begin hi = fa; lo = fb; end else begin hi = fb; lo = fa; end
  d = hi.e - lo.e; mh = {hi.e != 0, hi.m, 3'b0}; ml = {lo.e != 0, lo.m, 3'b0};
  sticky = d > 11 ? |ml : |(ml & ~(11'h7ff << d)); ml = d > 11 ? '0 : ml >> d; ml[0] |= sticky;
  sum = hi.s ^ lo.s ? {1'b0, mh} - {1'b0, ml} : {1'b0, mh} + {1'b0, ml};
  lz = 12; for (int i = 0; i < 12; i++) if (sum[i]) lz = 4'(11 - i);
  r.s = hi.s;
  if (sum == 0) r = '0;
  else if (lz == 0) begin r.e = hi.e + 1; r.m = sum[10:4]; end
  else if (hi.e <= 8'(lz - 1)) begin r.e = 0; r.m = 7'(sum[9:3] << (hi.e == 0 ? 0 : hi.e - 1)); end
  else begin r.e = hi.e - 8'(lz) + 1; sum = sum << (lz - 1); r.m = sum[9:3]; end
  if (hi.e == '1) r = '{s: hi.s, e: '1, m: hi.m | (lo.e == '1 && hi.s != lo.s ? 7'h40 : 7'h0)};
 end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin y <= 0; ov <= 0; end else begin ov <= vld; if (vld) y <= r; end
endmodule
