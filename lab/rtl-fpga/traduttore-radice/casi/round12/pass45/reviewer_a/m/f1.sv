package pk; typedef enum logic [2:0] {IDLE=3'd1, RUN, WAIT_=3'd5, DONE} st_e; typedef union packed {logic [31:0] w; logic [3:0][7:0] b; struct packed {logic signed [15:0] hi; logic [15:0] lo;} h;} u_t;
 typedef struct packed {st_e s; u_t u; logic [1:0] k;} job_t; parameter int LUT [8] = '{3,1,4,1,5,9,2,6}; localparam logic [7:0][3:0] ROM = {4'd9,4'd8,4'd7,4'd6,4'd5,4'd4,4'd3,4'd2}; endpackage
module t60 import pk::*; (input clk, rst_n, go, input [31:0] d, output job_t o, output logic [31:0] y);
 job_t q [3]; logic [1:0] h; st_e s;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= '{default: '{s: IDLE, u: '1, k: '0}}; h <= 0; s <= IDLE; end else begin
  unique case (s) IDLE: if (go) s <= RUN; RUN: s <= d[0] ? WAIT_ : DONE; WAIT_: s <= s.next(); DONE: s <= s.first(); default: s <= IDLE; endcase
  if (s inside {RUN, WAIT_}) begin q[h].u.b[d[1:0]] <= d[31:24]; q[h].u.h.hi <= q[h].u.h.hi + $signed(d[15:0]); q[h].s <= s; h <= h == 2 ? 0 : h + 1; end
  foreach (q[i]) if (q[i].s == DONE) q[i].k <= q[i].k + 1; end
 assign o = q[h < 3 ? h : 0]; assign y = 32'(LUT[d[2:0]] * ROM[d[5:3]]) + 32'(q[0].u.h.hi);
endmodule
module t61 #(parameter W = 16, parameter F = 4)(input clk, input signed [W-1:0] a, b, input [1:0] mode, output logic signed [W-1:0] y, output logic sat);
 logic signed [2*W-1:0] p; logic signed [2*W-F-1:0] r; localparam signed [W-1:0] MX = {1'b0, {(W-1){1'b1}}}, MN = {1'b1, {(W-1){1'b0}}};
 always_comb begin p = a * b; case (mode) 0: r = p >>> F; 1: r = (p + (1 <<< (F-1))) >>> F; 2: r = (p >>> F) + (2*W-F)'({1'b0, p[F-1] & (|p[F-2:0] | p[F])}); default: r = p / (1 << F); endcase end
 always_ff @(posedge clk) begin sat <= r > MX || r < MN; y <= r > MX ? MX : r < MN ? MN : r[W-1:0]; end
endmodule
module t62(input clk, input [15:0] rq, input [3:0] p, output logic [15:0] g, output logic [3:0] id, output logic any);
 logic [31:0] dbl; logic [15:0] m; always_comb begin dbl = {rq, rq} >> p; m = dbl[15:0] & -dbl[15:0]; g = 16'({m, m} << p >> 16); id = '0; casez (g) 16'b1???????????????: id = 15; 16'b01??????????????: id = 14; 16'b001?????????????: id = 13; default: for (int i = 0; i < 13; i++) id |= g[i] ? 4'(i) : '0; endcase any = |rq; end
endmodule
module t63(input clk, scan_en, si, input [7:0] d, input te, en, output logic [7:0] q, output so);
 logic [7:0] r; logic l; wire gc; always_latch if (~clk) l <= en | te; assign gc = l & clk; always_ff @(posedge gc) r <= scan_en ? {r[6:0], si} : d ^ {r[0], r[7:1]}; assign so = r[7]; always_ff @(negedge clk) q <= r;
endmodule
module t64(input clk, rst_n, input [2:0] v, input [2:0][15:0] x, output logic [47:0] y, output logic [1:0] n);
 function automatic logic [2:0][15:0] pack3(input logic [2:0] v, input logic [2:0][15:0] x, output logic [1:0] n); n = 0; pack3 = '0; foreach (v[i]) if (v[2-i]) begin pack3[n] = x[2-i]; n++; end endfunction
 logic [1:0] c; logic [2:0][15:0] t; always_comb t = pack3(v, x, c); always_ff @(posedge clk or negedge rst_n) if (!rst_n) {y, n} <= '0; else {y, n} <= {t, c};
endmodule
module t65(input clk, input [63:0] a, b, input cin, output logic [64:0] s, output logic [127:0] m);
 logic [63:0][1:0] pg; logic [64:0] c; assign c[0] = cin; for (genvar i = 0; i < 64; i++) begin assign pg[i] = {a[i] ^ b[i], a[i] & b[i]}; assign c[i+1] = pg[i][0] | pg[i][1] & c[i]; assign s[i] = pg[i][1] ^ c[i]; end assign s[64] = c[64];
 logic [16:0][127:0] pp; always_comb begin pp = '0; for (int i = 0; i < 16; i++) case (a[2*i +: 2]) 1: pp[i+1] = pp[i] + (128'(b) << 2*i); 2: pp[i+1] = pp[i] + (128'(b) << 2*i + 1); 3: pp[i+1] = pp[i] + 128'(b) * 3 * (128'd1 << 2*i); default: pp[i+1] = pp[i]; endcase end always_ff @(posedge clk) m <= pp[16];
endmodule
module t66(input clk, input [4:0] wa, ra, input we, input [2:0] ws, input [127:0] d, output logic [31:0] q, output logic [31:0] w);
 logic [127:0] m [32]; logic [4:0] rr; always_ff @(posedge clk) begin if (we) m[wa][ws*16 +: 32] <= d[31:0]; rr <= ra; end assign q = m[rr][ws[1:0]*32 +: 32], w = m[ra][127 - 32*ws[1:0] -: 32];
endmodule
