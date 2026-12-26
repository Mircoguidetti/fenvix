module m(input clk, input [3:0] start = 9, output logic [3:0] q);
  logic [3:0] rom [8]; logic [2:0] i;
  initial begin rom[0] = start; for (int k = 1; k < 8; k++) rom[k] = rom[k-1] + 3; end
  always_ff @(posedge clk) i <= i + 1;
  assign q = rom[i];
endmodule
module t(input clk, input [3:0] s, output [3:0] q, q1);
  m u(.clk(clk), .q(q));
  m u1(.clk(clk), .start(4'd9), .q(q1));
endmodule
