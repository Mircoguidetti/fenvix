module m3(input clk, input we, input [3:0] a, input [3:0] b, input [7:0] d, output reg [7:0] y);
  reg [7:0] m [15:0];
  always @(posedge clk) begin if (we) m[a-1] <= d; y <= m[b]; end
endmodule
