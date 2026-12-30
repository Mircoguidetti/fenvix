// clocking: divider, glitch-free mux, gated domains, lockup latch, scan mux, reset sequencer, pulse sync, multi-bit handshake CDC
module cgate (input logic clk, en, te, output logic g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module div #(parameter int R = 4) (input logic clk, rst_n, output logic q); logic [$clog2(R)-1:0] c; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c <= '0; q <= 0; end else if (c == R/2-1) begin c <= '0; q <= ~q; end else c <= c + 1'b1; endmodule
module gfmux (input logic a, b, s, rst_n, output logic o); logic [1:0] ea, eb;
  always_ff @(posedge a or negedge rst_n) if (!rst_n) ea[0] <= 1; else ea[0] <= ~s & ~eb[1]; always_ff @(negedge a or negedge rst_n) if (!rst_n) ea[1] <= 1; else ea[1] <= ea[0];
  always_ff @(posedge b or negedge rst_n) if (!rst_n) eb[0] <= 0; else eb[0] <= s & ~ea[1]; always_ff @(negedge b or negedge rst_n) if (!rst_n) eb[1] <= 0; else eb[1] <= eb[0];
  assign o = (a & ea[1]) | (b & eb[1]); endmodule
module hs #(parameter int W = 8) (input logic cs, cd, rs, rd, v, input logic [W-1:0] d, output logic r, vo, output logic [W-1:0] q); logic rq, ak; logic [W-1:0] h; logic [2:0] sr; logic [1:0] sa;
  always_ff @(posedge cs or negedge rs) if (!rs) begin rq <= 0; h <= '0; sa <= '0; end else begin sa <= {sa[0], ak}; if (v & r) begin rq <= ~rq; h <= d; end end assign r = rq == sa[1];
  always_ff @(posedge cd or negedge rd) if (!rd) begin sr <= '0; vo <= 0; q <= '0; end else begin sr <= {sr[1:0], rq}; vo <= sr[2] ^ sr[1]; if (sr[2] ^ sr[1]) q <= h; end assign ak = sr[2]; endmodule
module e4 (input logic clk, rfclk, por_n, sel, input logic [3:0] en, input logic se, input logic [3:0] si, output logic [3:0] so, input logic [7:0] d, input logic v, output logic r, vo, output logic [7:0] q, output logic [3:0][15:0] st, output logic co, output logic [2:0] seq);
  logic d2, ck, rn; logic [3:0] gk; logic [3:0] rs;
  div #(4) u_d (.clk(rfclk), .rst_n(por_n), .q(d2)); gfmux u_m (.a(clk), .b(d2), .s(sel), .rst_n(por_n), .o(ck)); assign co = ck;
  always_ff @(posedge clk or negedge por_n) if (!por_n) begin rs <= '0; seq <= '0; end else begin rs <= {rs[2:0], 1'b1}; if (rs[3] && ~&seq) seq <= seq + 1; end assign rn = rs[3];
  for (genvar i = 0; i < 4; i++) begin : dom logic lk; cgate u (.clk, .en(en[i] & seq > i), .te(se), .g(gk[i]));
    always_ff @(posedge gk[i] or negedge rn) if (!rn) st[i] <= 16'(i); else if (se) st[i] <= {st[i][14:0], si[i]}; else st[i] <= st[i] * 16'd5 + (i == 0 ? 16'(d) : st[(i+3)%4]);
    always_latch if (!gk[i]) lk <= st[i][15]; assign so[i] = lk; end
  hs u_h (.cs(clk), .cd(rfclk), .rs(rn), .rd(por_n), .v, .d, .r, .vo, .q);
endmodule
