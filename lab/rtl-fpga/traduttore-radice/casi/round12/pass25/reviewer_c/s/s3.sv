module top(input clk, output reg [7:0] q);
  always @(posedge clk) begin : b reg [7:0] c; c = c + 1; q <= c; end
endmodule
