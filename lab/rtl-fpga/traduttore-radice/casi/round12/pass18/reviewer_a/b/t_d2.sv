module t_d2(input clk, input [7:0] a, b, input s, output reg [7:0] y);
  always @(posedge clk) begin y[3:0] <= #1 a; y[7:4] <= b; end
endmodule
