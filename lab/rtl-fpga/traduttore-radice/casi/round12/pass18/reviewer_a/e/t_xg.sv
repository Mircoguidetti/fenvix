module t_xg(input clk, input [3:0] n, input [7:0] a, output reg [7:0] y);
  reg [15:0] t; integer i; always @* begin t = a; for (i = 0; i < n; i = i + 1) t = {t[14:0], t[15] ^ t[3]}; y = t[15:8] ^ t[7:0]; end
endmodule
