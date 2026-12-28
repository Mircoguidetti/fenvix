// a11 quiet with a task
module t(input clk, input a, input [1:0] i, input [15:0] c, output reg [15:0] y); wire w = a & !a; task go; y = c; endtask always @(w) go; endmodule
