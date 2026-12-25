module t_d1(input clk, input [7:0] a, b, input s, output reg [7:0] y);
  always @(posedge clk) begin y <= #1 a; if (s) y <= #2 b; end
endmodule
