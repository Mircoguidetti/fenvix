module z1(input clk, input en, input [5:0] e, output [1:0] p);
  reg a1 = 0; always @(posedge clk) a1 = ~a1;
  reg [5:0] z2; always @(posedge clk) if (a1) z2 <= e; else z2 = e;
  assign p = {en, a1};
endmodule
