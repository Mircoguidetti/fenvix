module am3(input clk, input a, output reg r);
  parameter P = 1; reg y;
  always @(P) y = 1'b1;
  always @(posedge clk) r <= y ^ a;
endmodule
