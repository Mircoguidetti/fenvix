module q(input clk, input we, input [7:0] a, output reg [7:0] o);
  reg [7:0] t = 8'h11;
  always @(posedge clk) begin o <= t; if (we) t = a; o <= t ^ a; end
endmodule
