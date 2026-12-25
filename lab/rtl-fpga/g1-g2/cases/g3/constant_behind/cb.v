// a constant that an `always_comb` gives behind an `assign`: with --no-timing the bench sees it change at time 0
module cb(input clk, input [7:0] d, output reg [7:0] q, output one);
  reg one_r; always_comb one_r = 1'b1; assign one = one_r;
  initial q = 0; always @(posedge clk) q <= q + d;
endmodule
