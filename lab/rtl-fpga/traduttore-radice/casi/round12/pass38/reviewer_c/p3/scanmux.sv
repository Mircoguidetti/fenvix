module scanff #(parameter W=8)(input logic ck, rb, se, input logic [W-1:0] d, si, output logic [W-1:0] q); always_ff @(posedge ck, negedge rb) if (!rb) q <= '0; else q <= se ? si : d; endmodule
module scanmux(input logic clk, rst_n, tclk, tmode, trst_n, se, en, input logic [7:0] d, input logic si, output logic so, output logic [7:0] q, r, output logic lk);
  wire ck = tmode ? tclk : clk; wire rb = tmode ? trst_n : rst_n; logic gl; wire gck; always_latch if (!ck) gl <= en | se; assign gck = ck & gl;
  logic [7:0] a, b; scanff #(8) u0(gck, rb, se, d ^ b, {a[6:0], si}, a); scanff #(8) u1(ck, rb, se, a + b, {b[6:0], a[7]}, b);
  logic lock; always_latch if (!ck) lock = b[7]; assign so = lock; assign lk = gl; assign q = a; assign r = b;
endmodule
