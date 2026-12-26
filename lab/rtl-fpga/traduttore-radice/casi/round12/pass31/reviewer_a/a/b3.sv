module m(input clk, input rst_n = 1, input [3:0] a, output logic [3:0] q);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 3; else q <= a;
endmodule
module t(input clk, input [3:0] a, input rst_n = 1'b1, output [3:0] q, output [3:0] q2);
  m u(.clk(clk), .q(q), .a(a));
  m u2(.clk(clk), .q(q2), .a(a), .rst_n(rst_n));
endmodule
