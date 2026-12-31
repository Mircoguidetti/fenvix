package q_pkg;
  typedef enum logic [1:0] {RND_ZERO, RND_HALF_UP, RND_EVEN, RND_FLOOR} rnd_e;
  typedef struct packed { logic signed [15:0] mult; logic [4:0] shift; logic signed [8:0] zp; rnd_e rnd; } qcfg_t;
  function automatic logic signed [7:0] requant(input logic signed [31:0] x, input qcfg_t c);
    logic signed [47:0] p, r; logic half, sticky, inc;
    p = x * c.mult; r = p >>> c.shift; half = c.shift == 0 ? 1'b0 : p[c.shift - 1]; sticky = |(p & ((48'd1 << (c.shift == 0 ? 0 : c.shift - 1)) - 48'd1));
    case (c.rnd) RND_ZERO: inc = p < 0 && (half || sticky); RND_HALF_UP: inc = half; RND_EVEN: inc = half && (sticky || r[0]); default: inc = 1'b0; endcase
    r = r + 48'(inc) + 48'(c.zp);
    return r > 127 ? 8'sd127 : r < -128 ? -8'sd128 : r[7:0];
  endfunction
endpackage
module t import q_pkg::*; #(parameter N = 128, CH = 16) (input logic clk, rst_n, we, input logic [$clog2(CH)-1:0] wa, ch, input qcfg_t wd, input logic v, input logic signed [N-1:0][31:0] x, output logic [N-1:0][7:0] y, output logic yv, input logic relu, input logic signed [7:0] lo, hi);
  qcfg_t tab [CH]; qcfg_t c; logic v1; logic signed [31:0] x1 [N];
  always_ff @(posedge clk) begin if (we) tab[wa] <= wd; c <= tab[ch]; for (int i = 0; i < N; i++) x1[i] <= x[i]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {yv, v1} <= '0; else {yv, v1} <= {v1, v};
  for (genvar i = 0; i < N; i++) begin : l
    logic signed [7:0] q; assign q = requant(x1[i], c);
    always_ff @(posedge clk) if (v1) y[i] <= relu ? (q < lo ? lo : q > hi ? hi : q) : q;
  end
endmodule
