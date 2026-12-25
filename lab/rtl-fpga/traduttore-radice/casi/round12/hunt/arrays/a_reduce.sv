module a_reduce(input clk, input [1:0] i, input [7:0] d, output [7:0] s, x, output [7:0] mx);
  logic [7:0] m [0:3]; always_ff @(posedge clk) m[i] <= d;
  assign s = m.sum(); assign x = m.xor(); assign mx = m.and() | m.or() ^ m.product();
endmodule
