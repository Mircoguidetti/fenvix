// signed smallest / -1 in functions and wires that become constants
module a04(input clk, input signed [31:0] a, input s, output reg signed [31:0] q, output signed [63:0] w, output signed [31:0] m, output signed [39:0] e);
  localparam signed [31:0] MIN = 32'sh8000_0000;
  wire signed [31:0] n = s ? MIN : 32'sd12;
  wire signed [31:0] o = s ? -32'sd1 : 32'sd3;
  always @(posedge clk) q <= n / o;
  assign w = $signed(64'h8000_0000_0000_0000) / (s ? -64'sd1 : 64'sd7);
  assign m = MIN % (s ? -32'sd1 : a);
  assign e = 40'sh80_0000_0000 / (s ? -40'sd1 : 40'sd5);
endmodule
