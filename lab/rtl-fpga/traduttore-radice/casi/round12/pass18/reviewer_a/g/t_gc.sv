module t_gc(input clk, input [7:0] a, output [7:0] y);
  reg [7:0] c = 0; reg [7:0] n = 5; always @* begin n = c; if (c == 3) n = 0; else n = c + 1; end always @(posedge clk) c <= n; assign y = c;
endmodule
