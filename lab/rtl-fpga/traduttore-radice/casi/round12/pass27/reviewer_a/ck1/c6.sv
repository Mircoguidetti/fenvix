module sub(input ck, ok, input [3:0] a, output logic [3:0] q); always_ff @(posedge ck iff ok) q <= q + a; endmodule
module c6(input clk, c2, input [3:0] a, output logic [3:0] q, r);
  sub u(clk, c2, a, q); sub v(c2, clk, a, r);
endmodule
