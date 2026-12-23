module q(input clk, input [3:0] x, output reg [3:0] o0);
  event e;
  always @(posedge clk) begin o0 <= x; end
endmodule
