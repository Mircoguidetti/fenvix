module t_g7(input clk, input [7:0] a, output reg [7:0] o); reg [7:0] w = 5; always @(a) w = 1; always @(posedge clk) o <= w; endmodule
