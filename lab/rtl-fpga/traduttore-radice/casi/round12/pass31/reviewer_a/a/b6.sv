module m(input clk, input [3:0] a = 9, output logic [3:0] q);
  logic [3:0] r = a; 
  always_ff @(posedge clk) r <= r + 1; assign q = r;
endmodule
module t(input clk, output [3:0] q);
  logic [3:0] p = 2; always_ff @(posedge clk) p <= p + 3;
  m u(.clk(clk), .q(q), .a(p));
endmodule
