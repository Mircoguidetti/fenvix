module r1(input clk, input [7:0] d, output reg [7:0] q, output reg [7:0] c);
  reg [7:0] a;
  always @(posedge clk) a = d;
  always @(posedge clk) c <= a;
  always @(posedge clk) q <= d;
endmodule
