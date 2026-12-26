module m(input clk, input [3:0] start = 9, output logic [3:0] q);
  logic [3:0] r;
  initial r = start;
  always_ff @(posedge clk) r <= r + 1;
  assign q = r;
endmodule
module t(input clk, output [3:0] q, output [3:0] q2);
  wire [3:0] w = 4'd2;
  m u(.clk(clk), .start(w), .q(q));
  m u2(.clk(clk), .q(q2));
endmodule
