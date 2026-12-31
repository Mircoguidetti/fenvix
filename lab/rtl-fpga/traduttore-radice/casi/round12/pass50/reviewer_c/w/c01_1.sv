`define SZ 1
// row processor: 128 lanes, each a module with a lane struct in and out by arrays of packed structs, saturating requantise with per channel multiplier (Q31, rounding away from zero), zero point, clamp by relu6
package rq_pkg;
  typedef struct packed { logic signed [31:0] mult; logic [5:0] sh; logic signed [8:0] zp; logic signed [7:0] lo, hi; } rq_t;
  function automatic logic signed [31:0] srdhm(input logic signed [31:0] a, b);
    logic signed [63:0] p, nu; logic ov; ov = a == b && a == 32'sh8000_0000; p = 64'(a) * 64'(b); nu = p >= 0 ? 64'sd1 << 30 : 64'sd1 - (64'sd1 << 30);
    return ov ? 32'sh7fff_ffff : 32'((p + nu) / (64'sd1 << 31));
  endfunction
  function automatic logic signed [31:0] rdivpot(input logic signed [31:0] x, input logic [5:0] e);
    logic signed [31:0] mask, rem, th; mask = (32'sd1 << e[4:0]) - 1; rem = x & mask; th = (mask >>> 1) + (x < 0 ? 1 : 0); return (x >>> e[4:0]) + (rem > th ? 1 : 0);
  endfunction
endpackage
module lane_rq import rq_pkg::*; (input logic clk, input logic en, input logic signed [31:0] x, input rq_t c, output logic signed [7:0] y);
  logic signed [31:0] a; rq_t c1; logic e1; logic signed [31:0] b;
  always_ff @(posedge clk) begin e1 <= en; if (en) begin a <= srdhm(x, c.mult); c1 <= c; end if (e1) y <= b < 32'(c1.lo) ? c1.lo : b > 32'(c1.hi) ? c1.hi : b[7:0]; end
  assign b = rdivpot(a, c1.sh) + 32'(c1.zp);
endmodule
module c01 import rq_pkg::*; #(parameter int N = `ifdef SZ `SZ `else 4 `endif) (input logic clk, cw, input logic [$clog2(N)-1:0] ca, input rq_t cd, input logic [N-1:0] en, input logic signed [N-1:0][31:0] x, output logic signed [N-1:0][7:0] y);
  rq_t [N-1:0] cfg; always_ff @(posedge clk) if (cw) cfg[ca] <= cd;
  lane_rq l [N-1:0] (.clk, .en, .x, .c(cfg), .y);
endmodule
