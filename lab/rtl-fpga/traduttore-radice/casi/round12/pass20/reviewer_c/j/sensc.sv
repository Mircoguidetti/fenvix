module t_sensc(input clk, input clkb, input [7:0] a, output reg [7:0] o); always @(posedge clk or posedge clkb) if (clkb) o <= 0; else o <= a; endmodule
