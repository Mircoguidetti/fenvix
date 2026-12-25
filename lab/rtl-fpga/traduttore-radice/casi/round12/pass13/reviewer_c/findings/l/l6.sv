module l6(input clk, input [3:0] a, output logic [3:0] q, output logic [3:0] y);
  wire hi = 1; logic x; always @(posedge hi) x <= 1;
  always_ff @(posedge clk) q <= q + a + x;
  wire off = 0; wire [3:0] lp; assign lp = off ? lp + 1 : a; assign y = lp;
endmodule
