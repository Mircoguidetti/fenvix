module m(input clk, input [3:0] start = 9, output logic [3:0] q);
  logic [3:0] r = start;
  logic [3:0] tab [4] = '{default: start};
  always_ff @(posedge clk) r <= r + 1;
  assign q = r ^ tab[r[1:0]];
endmodule
module t(input clk, input [3:0] s, output [3:0] q);
  m u(.clk(clk), .start(s), .q(q));
endmodule
