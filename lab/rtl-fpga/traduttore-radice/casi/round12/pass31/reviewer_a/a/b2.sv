module m(input clk, input en = 1, input [3:0] a, output logic [3:0] q);
  always_ff @(posedge clk) if (en) q <= a;
endmodule
module t(input clk, input [3:0] a, input e, output [3:0] q, output [3:0] q2);
  m u(.clk(clk), .q(q), .a(a));
  m u2(.clk(clk), .q(q2), .a(a), .en(e));
endmodule
