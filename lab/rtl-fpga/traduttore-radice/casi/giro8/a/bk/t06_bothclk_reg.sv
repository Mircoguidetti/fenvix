module t06_bothclk_reg(input clk, input clkb, input [3:0] a, output reg [3:0] q, r); reg [3:0] c; always @(posedge clkb) c <= a; always @(posedge clk) begin q <= c; r <= clkb ? a : c; end endmodule
