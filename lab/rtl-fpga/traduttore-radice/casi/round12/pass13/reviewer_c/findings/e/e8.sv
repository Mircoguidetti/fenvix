module e8(input clk, input en, input [3:0] a, output logic [3:0] y, output g);
  logic l; initial l <= 1; always_latch if (!clk) l = en; assign g = clk & l;
  always_ff @(posedge g) y <= y + a;
endmodule
