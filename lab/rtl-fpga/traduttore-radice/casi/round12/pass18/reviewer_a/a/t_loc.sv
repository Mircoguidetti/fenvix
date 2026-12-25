module t_loc(input clk, input [7:0] a, output reg [7:0] y);
  always @(posedge clk) begin : b reg [7:0] c; c = c + a; y <= c; end
endmodule
