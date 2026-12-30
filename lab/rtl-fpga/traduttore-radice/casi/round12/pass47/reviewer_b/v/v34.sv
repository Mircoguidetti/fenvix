// two clocks unrelated with handshake cdc, pulse sync, mux select with latch based memory
module v34(input logic ca, cb, ra_n, rb_n, send, input logic [7:0] d, output logic rdy, output logic [7:0] q, output logic qv, input logic lwe, input logic [1:0] lwa, lra, output logic [7:0] lq);
  logic rq, ak, r1, r2, r3, k1, k2; logic [7:0] h; assign rdy = rq == k2;
  always_ff @(posedge ca or negedge ra_n) if (!ra_n) {rq, k1, k2} <= 0; else begin {k2, k1} <= {k1, ak}; if (send & rdy) rq <= ~rq; end always_ff @(posedge ca) if (send & rdy) h <= d;
  always_ff @(posedge cb or negedge rb_n) if (!rb_n) begin {r1, r2, r3, ak, qv} <= 0; q <= 0; end else begin {r3, r2, r1} <= {r2, r1, rq}; qv <= r3 ^ r2; if (r3 ^ r2) begin q <= h; ak <= r2; end end
  logic [7:0] m [4]; logic [3:0] wl; logic [7:0] dl; always_ff @(posedge ca) dl <= d; logic [3:0] we_l; always_latch if (!ca) we_l = 4'(lwe) << lwa; assign wl = we_l & {4{ca}};
  for (genvar i=0;i<4;i++) always_latch if (wl[i]) m[i] = dl; assign lq = m[lra];
endmodule
