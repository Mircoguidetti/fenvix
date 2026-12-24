module r38c(input clk, input clk2, input en, input [5:0] d, input [5:0] e);
  reg [1:0] m1; always @(posedge clk2) m1[0] = e; always @(posedge clk2) m1[1] = d;
  reg a3 = 0; always @(posedge clk) a3 = ~a3;
  reg [1:0] t4; always @(posedge a3) t4 = (m1 - e);
endmodule
