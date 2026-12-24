// @ icgneg - clk=2
module icgneg(input clk, input en, input [2:0] d, output reg q);
  reg l; always @* if (!clk) l = en;
  wire g = clk & l;
  always @(negedge g) q <= d[0];
endmodule
