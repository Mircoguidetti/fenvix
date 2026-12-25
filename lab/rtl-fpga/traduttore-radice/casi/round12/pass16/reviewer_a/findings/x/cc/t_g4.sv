module t_g4(input clk, input [7:0] a, output reg [7:0] o); reg [7:0] w = 5; wire z = 0; always @* if (z) w = 1; else w = 2; always @(posedge clk) o <= w + a; endmodule
