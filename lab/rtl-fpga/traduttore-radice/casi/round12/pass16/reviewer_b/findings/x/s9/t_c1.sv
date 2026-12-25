module t_c1(input clk, a, output [3:0] z); reg [3:0] y = 1; parameter T = 7; always @* y = T; assign z = y; endmodule //S clk=0;clk=1 //O z //W 1 1
