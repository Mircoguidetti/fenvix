// styles: parameter type, virtual class static functions, interface functions with modport import, assertions, let, inside, foreach over 2 dims
`define FF(q, d, rv) always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= rv; else q <= d;
virtual class Arith #(parameter int W = 8, parameter int F = 4); typedef logic signed [W-1:0] q_t; typedef logic signed [2*W-1:0] d_t;
  static function q_t mulr(input q_t a, b); d_t p; p = a * b; p = p + d_t'(1 << (F-1)); return sat(p >>> F); endfunction
  static function q_t sat(input d_t x); localparam d_t MX = d_t'((1 << (W-1)) - 1); return x > MX ? q_t'(MX) : x < -MX - 1 ? q_t'(-MX - 1) : q_t'(x); endfunction endclass
interface vr_if #(parameter type T = logic [7:0]) (input logic clk); logic v, r; T d; function automatic logic fire(); return v && r; endfunction modport m (output v, d, input r, import fire); modport s (input v, d, output r, import fire); endinterface
module skid #(parameter type T = logic [7:0]) (input logic clk, rst_n, vr_if.s i, vr_if.m o); T b; logic f; assign i.r = !f; assign o.v = f || i.v; assign o.d = f ? b : i.d;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) f <= 0; else if (i.v && i.r && !o.r) f <= 1; else if (o.r) f <= 0; always_ff @(posedge clk) if (i.v && i.r && !o.r) b <= i.d;
  assert property (@(posedge clk) disable iff (!rst_n) o.v && !o.r |=> o.v) else $error("drop"); endmodule
module g01b (input logic clk, rst_n, iv, output logic ir, input logic signed [15:0][15:0] a, b, output logic ov, input logic orr, output logic signed [15:0][15:0] y, output logic [2:0][3:0][1:0] cl, output logic any);
  typedef struct packed {logic [3:0] tag; logic signed [15:0][15:0] v;} vt_t; typedef enum logic [2:0] {S0, S1, S2, S3, S4} s_e; s_e s, sn; let two(xx) = 2'(xx) * 2'd2;
  vr_if #(vt_t) x (.clk), z (.clk); vr_if #(.T(logic signed [255:0])) w (.clk); logic [3:0] tg;
  skid #(vt_t) u (.clk, .rst_n, .i(x.s), .o(z.m)); skid #(logic signed [255:0]) u2 (.clk, .rst_n, .i(w), .o(q)); vr_if #(.T(logic signed [255:0])) q (.clk);
  assign x.v = iv; assign ir = x.r; assign x.d.tag = tg; for (genvar i = 0; i < 16; i++) assign x.d.v[i] = Arith#(16, 8)::mulr(a[i], b[i]);
  assign w.v = z.v; assign z.r = w.r; assign w.d = z.d.v ^ 256'(z.d.tag); assign ov = q.v; assign q.r = orr; assign y = q.d;
  `FF(tg, tg + 4'(x.fire()), '0) `FF(s, sn, S0)
  always_comb begin sn = s; unique case (s) inside S0: if (iv) sn = S1; [S1:S2]: sn = s.next(); S3: sn = q.fire() ? S4 : S3; S4: sn = S0; default: sn = S0; endcase any = s inside {S1, S3}; end
  always_comb foreach (cl[i, j]) cl[i][j] = two(a[i][j]) + 2'(b[j][i] & s[0]);
  initial assert (16 == $size(a)) else $fatal(1, "size");
  cover property (@(posedge clk) ov && orr);
endmodule
