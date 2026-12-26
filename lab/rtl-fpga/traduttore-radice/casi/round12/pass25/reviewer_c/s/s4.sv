module top(input clk, input x, input [7:0] d, output reg [7:0] q);
  always @(posedge clk) begin : b reg [7:0] c; if (x) c = d; q <= c; end
endmodule
