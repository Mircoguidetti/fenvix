module rstsync (input clk, arst_n, te, output rst_n); reg [1:0] r; always @(posedge clk or negedge arst_n) if (!arst_n) r <= 2'b0; else r <= {r[0], 1'b1}; assign rst_n = te ? arst_n : r[1]; endmodule
module icg (input logic ck, e, se, output logic eck); logic q; always_ff @(negedge ck) q <= e | se; assign eck = ck & q; endmodule
module icgl (input logic ck, e, se, output logic eck); logic q; always_latch if (~ck) q <= e | se; assign eck = ck & q; endmodule
module gfmux (input c0, c1, s, r_n, output co); reg [1:0] a, b;
 always @(posedge c0 or negedge r_n) if (!r_n) a[0] <= 1; else a[0] <= ~s & ~b[1]; always @(negedge c0 or negedge r_n) if (!r_n) a[1] <= 1; else a[1] <= a[0];
 always @(posedge c1 or negedge r_n) if (!r_n) b[0] <= 0; else b[0] <= s & ~a[1]; always @(negedge c1 or negedge r_n) if (!r_n) b[1] <= 0; else b[1] <= b[0];
 assign co = (c0 & a[1]) | (c1 & b[1]); endmodule
module clkdiv #(parameter N = 3) (input clk, rst_n, output reg o); reg [$clog2(N)-1:0] c; always @(posedge clk or negedge rst_n) if (!rst_n) begin c <= 0; o <= 0; end else if (c == N-1) begin c <= 0; o <= ~o; end else c <= c + 1; endmodule
module clk1 (input logic clk_a, clk_b, arst_n, te, sel, input logic [3:0] en, input logic [7:0] d, output logic [3:0][7:0] q, output logic [7:0] cdc_q, output logic [7:0] ddr, output logic [7:0] m, output logic [3:0] dv, output logic pulse_o);
 wire ra_n, rb_n; rstsync r0 (clk_a, arst_n, te, ra_n); rstsync r1 (clk_b, arst_n, te, rb_n);
 for (genvar i = 0; i < 4; i++) begin : g logic gk; if (i % 2) begin : a icg u (.ck(clk_a), .e(en[i]), .se(te), .eck(gk)); end else begin : b icgl u (.ck(clk_a), .e(en[i]), .se(te), .eck(gk)); end
  always_ff @(posedge gk or negedge ra_n) if (!ra_n) q[i] <= '0; else q[i] <= i == 0 ? d : q[i-1] + d; end
 // pulse / toggle handshake
 logic req_t, ack_t; logic [2:0] rs, as; logic [7:0] hold;
 always_ff @(posedge clk_a or negedge ra_n) if (!ra_n) begin req_t <= 0; as <= 0; hold <= 0; end else begin as <= {as[1:0], ack_t}; if (en[0] && as[1] == req_t) begin req_t <= ~req_t; hold <= d; end end
 always_ff @(posedge clk_b or negedge rb_n) if (!rb_n) begin ack_t <= 0; rs <= 0; cdc_q <= 0; pulse_o <= 0; end else begin rs <= {rs[1:0], req_t}; pulse_o <= rs[2] ^ rs[1]; if (rs[2] ^ rs[1]) cdc_q <= hold; ack_t <= rs[2]; end
 logic [7:0] rp, rn; always_ff @(posedge clk_a) rp <= d; always_ff @(negedge clk_a) rn <= ~d; assign ddr = clk_a ? rp : rn;
 wire cm; gfmux u_m (clk_a, clk_b, sel, arst_n, cm); always @(posedge cm or negedge arst_n) if (!arst_n) m <= 0; else m <= m + d;
 wire x0, x1, x2; reg x3; assign dv = {x3, x2, x1, x0}; clkdiv #(3) d0 (clk_a, ra_n, x0); clkdiv #(2) d1 (x0, ra_n, x1); clkdiv #(4) d2 (clk_b, rb_n, x2); always @(posedge x1 or negedge ra_n) if (!ra_n) x3 <= 0; else x3 <= ^q[1];
endmodule
