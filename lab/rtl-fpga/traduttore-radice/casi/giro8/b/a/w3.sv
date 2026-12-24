module w3(input clk, input [7:0] d, input a,b, output reg [7:0] c);
  reg [7:0] m;
  always @(posedge clk) if (a) m <= d;
  always @(posedge clk) if (b) m <= ~d;
  always @(posedge clk) c <= m;
endmodule
