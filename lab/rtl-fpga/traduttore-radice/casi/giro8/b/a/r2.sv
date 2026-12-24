module r2(input clk, input [7:0] d, output reg [7:0] c);
  reg [7:0] a;
  always @(posedge clk) c <= a;
  always @(posedge clk) a = d;
endmodule
