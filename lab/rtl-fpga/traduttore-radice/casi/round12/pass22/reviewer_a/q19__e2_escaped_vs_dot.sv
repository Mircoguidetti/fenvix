// e2 escaped vs dot
module c(input clk, input [7:0] a); logic [7:0] x; always_ff @(posedge clk) x <= a; endmodule
module t(input clk, input [7:0] a, output logic [7:0] g, h); c u(clk, a); logic [7:0] \u.x ; always_ff @(posedge clk) \u.x <= a + 1; logic [7:0] u__DOT__x; always_ff @(posedge clk) u__DOT__x <= a + 5; logic [7:0] r; always_ff @(posedge clk) r <= a; assign g = {u.x[3:0] ^ \u.x [3:0], u__DOT__x[3:0]}; logic [7:0] r1, r5; always_ff @(posedge clk) begin r1 <= a + 1; r5 <= a + 5; end assign h = {r[3:0] ^ r1[3:0], r5[3:0]}; endmodule
