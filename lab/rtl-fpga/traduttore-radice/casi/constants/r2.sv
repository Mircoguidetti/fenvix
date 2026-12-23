module r2(input clk, input [7:0] d, output reg [63:0] a);
  always @(posedge clk) a <= d + int'(3.0e9);
endmodule
