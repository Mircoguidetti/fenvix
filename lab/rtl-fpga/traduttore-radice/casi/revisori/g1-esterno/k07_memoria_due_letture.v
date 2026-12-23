module q(input clk, input we, input [4:0] i, j, k, input [7:0] a, output [7:0] o, p);
  reg [7:0] m [0:31];
  always @(posedge clk) if (we) m[i] <= a;
  assign o = m[j]; assign p = m[k];
endmodule
