module a14(input clk, input [2:0] a, input we, input [7:0] d, input [2:0] b, output reg [7:0] y);
  reg [7:0] m [0:7];
  always @(posedge clk) begin if (we) m[a] <= d; y <= m[b-3]; end
endmodule
