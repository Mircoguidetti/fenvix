module d1(input clk, input v, input [3:0] off, output r);
  reg [3:0] wp;
  always @(posedge clk) if (v & r) wp <= wp + 1;
  assign r = ~&wp[1:0] | off[3];
endmodule
