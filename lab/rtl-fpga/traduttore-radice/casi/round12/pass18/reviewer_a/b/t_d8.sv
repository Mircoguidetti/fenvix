module t_d8(input clk, input [7:0] a, b, input s, output reg [7:0] y, z);
  always @(posedge clk) begin {y, z} <= #1 {a, b}; if (s) z <= #1 a; end
endmodule
