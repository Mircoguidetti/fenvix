// two clocks, reset synchroniser, handshake with toggle, clock mux with latches free of glitches, divided clock
//C ca=2,cb=6
//R -
module rsy(input logic c, rn, output logic o); logic m; always_ff @(posedge c or negedge rn) if (!rn) {o, m} <= 0; else {o, m} <= {m, 1'b1}; endmodule
module t(input logic ca, cb, rn, se, v, input logic [15:0] d, output logic r, output logic qv, output logic [15:0] q, output logic [7:0] dc);
 logic ra, rb, tg, ack; logic [15:0] h; logic [2:0] s, b; rsy x(ca, rn, ra), y(cb, rn, rb); assign r = tg == ack; logic [1:0] am; assign ack = am[1];
 always_ff @(posedge ca or negedge ra) if (!ra) begin tg <= 0; h <= 0; am <= 0; end else begin am <= {am[0], s[2]}; if (v & r) begin h <= d; tg <= ~tg; end end
 always_ff @(posedge cb or negedge rb) if (!rb) begin s <= 0; qv <= 0; q <= 0; end else begin s <= {s[1:0], tg}; qv <= s[2] ^ s[1]; if (s[2] ^ s[1]) q <= h; end
 logic div; always_ff @(posedge ca or negedge ra) if (!ra) div <= 0; else div <= ~div; always_ff @(posedge div or negedge ra) if (!ra) dc <= 0; else dc <= dc + 8'(se) + 1;
endmodule
