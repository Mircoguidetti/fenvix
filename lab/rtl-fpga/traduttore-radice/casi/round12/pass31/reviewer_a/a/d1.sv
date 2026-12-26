module m(input clk, input [3:0] start = 9, output logic [3:0] q);
  logic [3:0] r = 0;
  always_ff @(posedge clk) r <= r + start;
  assign q = r;
endmodule
module t(input clk, output [3:0] q, q2);
  m u(.clk(clk), .start(), .q(q));
  m u2(.clk(clk), .q(q2));
endmodule
