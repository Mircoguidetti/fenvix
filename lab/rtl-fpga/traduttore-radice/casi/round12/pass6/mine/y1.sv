module y1(input clk, input en, input [5:0] e, output [5:0] o);
  reg a1 = 0; always @(posedge clk) a1 <= en;
  reg [5:0] z2; always @(posedge clk) if (a1) z2 <= e; else z2 = e;
  assign o = z2;
endmodule
