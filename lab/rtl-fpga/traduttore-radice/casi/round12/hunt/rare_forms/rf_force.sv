module rf_force(input clk, input [7:0] a, input c, output logic [7:0] q);
  logic [7:0] r; always_ff @(posedge clk) r <= a; always_ff @(posedge clk) if (c) force r = 8'h55; else release r; assign q = r;
endmodule
