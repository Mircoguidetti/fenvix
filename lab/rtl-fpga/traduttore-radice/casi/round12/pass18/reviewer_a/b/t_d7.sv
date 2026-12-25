module t_d7(input clk, input [7:0] a, b, input s, output reg [7:0] y);
  reg [7:0] m [4]; always @(posedge clk) begin m[a[1:0]] <= #1 b; if (s) m[0] <= a; y <= m[b[1:0]]; end
endmodule
