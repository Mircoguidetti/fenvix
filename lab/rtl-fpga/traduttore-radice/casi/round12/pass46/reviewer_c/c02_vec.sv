package vp;
  localparam int LANES = 64;
  typedef enum logic [3:0] {VADD, VSUB, VMUL, VMIN, VMAX, VABS, VSRA, VSEL, VAVG, VMACH, VRELU, VCLIP} op_e;
  typedef logic signed [15:0] elem_t;
  typedef elem_t [LANES-1:0] vec_t;
  typedef struct packed { logic v; op_e op; logic [3:0] sh; logic [LANES-1:0] mask; logic sat; } ctl_t;
  function automatic elem_t clip(logic signed [32:0] x, logic sat);
    if (sat && x > 33'sd32767) clip = 16'sh7fff; else if (sat && x < -33'sd32768) clip = 16'sh8000; else clip = elem_t'(x);
  endfunction
  function automatic logic signed [32:0] rsh(logic signed [31:0] x, logic [3:0] n);
    logic signed [32:0] t; t = 33'(x); if (n != 0) t = t + (33'sd1 <<< (n - 4'd1)); return t >>> n;
  endfunction
endpackage
module c02 import vp::*; (input clk, rst, input ctl_t c, input vec_t a, b, old, output vec_t y, output logic yv, output logic [6:0] nsat, output elem_t mx, output logic [5:0] argmx);
  ctl_t c1; vec_t a1, b1, o1; vec_t r; logic [LANES-1:0] s;
  always_ff @(posedge clk) if (rst) c1 <= '0; else begin c1 <= c; if (c.v) begin a1 <= a; b1 <= b; o1 <= old; end end
  always_comb begin
    for (int i = 0; i < LANES; i++) begin
      automatic logic signed [32:0] t;
      case (c1.op)
        VADD: t = a1[i] + b1[i];
        VSUB: t = a1[i] - b1[i];
        VMUL: t = rsh(a1[i] * b1[i], c1.sh);
        VMIN: t = $signed(a1[i]) < $signed(b1[i]) ? $signed(a1[i]) : $signed(b1[i]);
        VMAX: t = $signed(a1[i]) > $signed(b1[i]) ? $signed(a1[i]) : $signed(b1[i]);
        VABS: t = a1[i][15] ? -33'($signed(a1[i])) : 33'($signed(a1[i]));
        VSRA: t = $signed(a1[i]) >>> b1[i][3:0];
        VSEL: t = c1.mask[LANES-1-i] ? $signed(a1[i]) : $signed(b1[i]);
        VAVG: t = ($signed(a1[i]) + $signed(b1[i]) + 1) >>> 1;
        VMACH: t = rsh(a1[i] * b1[i] + o1[i], c1.sh);
        VRELU: t = $signed(a1[i]) > 0 ? $signed(a1[i]) : 33'sd0;
        default: t = 33'sd0;
      endcase
      r[i] = c1.mask[i] ? clip(t, c1.sat) : o1[i];
      s[i] = c1.mask[i] & (r[i] != t[15:0]);
    end
  end
  always_ff @(posedge clk) if (rst) begin yv <= 0; y <= '0; nsat <= 0; end else begin yv <= c1.v; if (c1.v) begin y <= r; nsat <= 7'($countones(s)); end end
  always_comb begin mx = y[0]; argmx = 0; for (int i = 1; i < LANES; i++) if ($signed(y[i]) > mx) begin mx = y[i]; argmx = 6'(i); end end
endmodule
