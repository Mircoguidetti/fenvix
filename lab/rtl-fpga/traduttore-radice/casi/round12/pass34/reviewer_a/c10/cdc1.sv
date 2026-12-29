module t(input ca, cb, rst_n, input [7:0] d, input req, output logic [7:0] q, output logic v, output busy);
 logic tg, a1, a2, b1, b2, b3; logic [7:0] h; assign busy = tg ^ a2;
 always_ff @(posedge ca or negedge rst_n) if (!rst_n) {tg, a1, a2} <= '0; else begin {a2, a1} <= {a1, b3}; if (req && !busy) begin tg <= ~tg; h <= d; end end
 always_ff @(posedge cb or negedge rst_n) if (!rst_n) {b1, b2, b3, v} <= '0; else begin {b3, b2, b1} <= {b2, b1, tg}; v <= b2 ^ b3; if (b2 ^ b3) q <= h; end endmodule
