module q(input clk, input we, input [7:0] a, output [7:0] o);
  bit [7:0] h = 8'hA5; int k = -3;
  always @(posedge clk) if (we) h[a[2:0]] <= a[7];
  always @(posedge clk) if (we) k <= k + a;
  assign o = h ^ k[31:24];
endmodule
