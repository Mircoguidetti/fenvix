module v3(input clk, input en, input te, input [7:0] d, output logic [7:0] q, output logic [7:0] r, output g);
  logic l; always_latch if (!clk) l = en | te; assign g = clk & l; always_ff @(posedge g) q <= d; always_ff @(negedge clk) if (l) r <= q ^ d; 
endmodule
