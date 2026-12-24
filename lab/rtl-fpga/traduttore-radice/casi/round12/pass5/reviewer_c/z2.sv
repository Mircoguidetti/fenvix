module z2(input clk, input [3:0] d, input [1:0] e, output [3:0] o);
  logic [3:0] v;
  always @(posedge clk) v[1:0] = d[1:0];
  always @(posedge clk) if (e[0]) v[3:2] = d[3:2] ^ {2{e[1]}};
  assign o = ~v;
endmodule
