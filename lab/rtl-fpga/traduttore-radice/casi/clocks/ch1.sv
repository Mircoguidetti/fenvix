module ch1(input clk, input [3:0] d, input [3:0] z, output reg [3:0] q, output reg [3:0] a, output reg [3:0] b, output reg [3:0] c);
  always @(d) a <= ~d;
  always @(d) b = ~d;
  always @(d) c = d ^ ~z;
  always @(posedge clk) q <= a ^ b ^ c;
endmodule
