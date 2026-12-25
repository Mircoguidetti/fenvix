module t_g2(input clk, input [7:0] a, output reg [7:0] o); reg [7:0] w = 5; always_comb w = 7; always @(posedge clk) o <= w + a; endmodule
