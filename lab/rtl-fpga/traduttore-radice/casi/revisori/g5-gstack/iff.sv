module q(input clk, input [3:0] d, output [3:0] o);
  reg [3:0] a;
  always_ff @(posedge clk iff d[0]) a <= d;
  assign o = a;
endmodule
