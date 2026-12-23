module al1(input clk, input a, output reg q);
  
  reg eop;
  always @(*) eop = 1'b1;
  
  always @(posedge clk) q <= eop ^ a;
endmodule
