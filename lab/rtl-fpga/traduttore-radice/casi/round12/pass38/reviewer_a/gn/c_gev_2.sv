//C clk=2
module c_gev_2(input clk, input clk2, input x, y, input [1:0] d, output [5:0] o);
  logic [1:0] q1 = 0; always @(x or d) q1 <= q1 + 1;
  logic l2; always_latch if (clk) l2 = (q1 == 1);
  wire w3 = (q1 == 1);
  logic [1:0] q4; always @(posedge clk) q4 <= d;
  assign o = {2'(q1), 2'(l2), 2'(q4)};
endmodule
