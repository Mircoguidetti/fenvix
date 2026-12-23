module m4(input clk, input we, input [5:0] a, input [5:0] b, input [7:0] d, output reg [7:0] y);
  reg [7:0] m [35:4];
  always @(posedge clk) begin if (we) m[a] <= d; y <= m[b]; end
endmodule
