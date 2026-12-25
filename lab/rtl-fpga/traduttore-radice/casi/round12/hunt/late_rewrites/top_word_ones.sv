module top_word_ones(input clk, input [6:0] s, input c, output logic [69:0] q, output z);
  logic [69:0] r;
  always_ff @(posedge clk) if (c) r <= 0; else r[s +: 5] <= '1;
  assign q = r; assign z = r == 70'h3f_ffff_ffff_ffff_ffff;
endmodule
