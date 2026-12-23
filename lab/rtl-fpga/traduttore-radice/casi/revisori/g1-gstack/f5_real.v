module q(input clk, input [3:0] x, output reg [3:0] o0);
  real r; time t; integer i;
  always @(posedge clk) begin o0 <= x; i <= i + x; end
endmodule
