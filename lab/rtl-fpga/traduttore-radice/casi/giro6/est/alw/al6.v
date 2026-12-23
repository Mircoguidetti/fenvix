// lista incompleta
module al6(input clk, input a, input b, output reg q);
  reg y;
  always @(a) y = a ^ b;
  always @(posedge clk) q <= y;
endmodule
